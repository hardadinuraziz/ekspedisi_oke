import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sarana_hijau/data/repositories/logistics_repository.dart';
import 'package:sarana_hijau/data/services/firebase_backend_service.dart';
import 'package:sarana_hijau/data/services/maps_bridge.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';

enum MapPickMode { none, pickup, dropoff }

/// Shared application ViewModel (MVVM) connecting:
/// - Google Places Autocomplete & Google Routes API (real road polylines, km, ETA)
/// - Firebase Auth & Cloud Firestore real-time sync (with safe local fallback)
/// - Separate Customer (`/`), Driver (`/#/driver`), and Admin (`/#/admin`) portals
class AppViewModel extends ChangeNotifier {
  AppViewModel({
    required this._repository,
    FirebaseBackendService? backend,
  }) : _backend = backend ?? FirebaseBackendService() {
    _initRealtimeSync();
  }

  final LogisticsRepository _repository;
  final FirebaseBackendService _backend;

  StreamSubscription<AuthUserProfile?>? _authSub;
  StreamSubscription<List<ShipmentOrder>>? _ordersSub;

  AuthUserProfile? _currentUser;
  bool _cloudOrdersSynced = false;
  List<ShipmentOrder> _cloudOrders = const [];

  AppRole _role = AppRole.customer;
  int _customerTabIndex = 0;
  CustomerMode _customerMode = CustomerMode.pertanian;
  int _checkoutStep = 1;
  int _ordersFilterTab = 0;
  bool _chatOpen = false;
  bool _docsOpen = false;
  int _ratingGiven = 0;
  String _reviewText = '';
  bool _reviewSubmitted = false;
  MapPickMode _mapPickMode = MapPickMode.none;
  bool _isComputingRoute = false;

  final List<FleetUnit> _fleetUnits = [
    const FleetUnit(
      id: 'f1',
      name: 'Colt Diesel Engkel (CDE)',
      plateNumber: 'H 8421 CG',
      capacityLabel: '2.2 Ton',
      specs: ['Bak Ventilasi', 'Terpal Dobel', 'Ban Medan Kebun'],
      verified: true,
    ),
    const FleetUnit(
      id: 'f2',
      name: 'Pickup L300 Rak Bibit',
      plateNumber: 'H 1940 BF',
      capacityLabel: '1.0 Ton',
      specs: ['Jaring Paranet', 'Tinggi s/d 2m'],
      verified: true,
    ),
  ];

  int _vendorTabIndex = 0;
  bool _driverOnline = true;
  int _driverActiveStep = 1;
  bool _pickupPhotoTaken = false;
  bool _epodSigned = false;

  int _adminTabIndex = 0;
  OrderStatus? _adminOrderFilter;
  String _vendorRegionFilter = 'Semua';

  int _simModal = 1850000;
  int _simJual = 2250000;
  int _simExtra = 120000;

  static const List<VehicleCatalogItem> vehicleCatalog = [
    VehicleCatalogItem(
      id: 'pickup',
      name: 'Pickup L300 / Gran Max',
      shortName: 'Pickup L300',
      maxWeightKg: 1000,
      dimensions: '2.4 × 1.6 × 1.4 m',
      baseFare: 350000,
      perKmRate: 3200,
      fullDayFare: 950000,
      agriNote: 'Lincah di jalan kebun & desa sempit',
    ),
    VehicleCatalogItem(
      id: 'cde',
      name: 'Engkel Bak / Box (CDE)',
      shortName: 'CDE Engkel',
      maxWeightKg: 2200,
      dimensions: '3.1 × 1.7 × 1.7 m',
      baseFare: 550000,
      perKmRate: 4100,
      fullDayFare: 1450000,
      agriNote: 'Ideal untuk buah, sayur & keranjang panen',
    ),
    VehicleCatalogItem(
      id: 'cdd',
      name: 'Double Engkel (CDD)',
      shortName: 'CDD 6 Ban',
      maxWeightKg: 4500,
      dimensions: '4.2 × 2.0 × 1.9 m',
      baseFare: 850000,
      perKmRate: 5200,
      fullDayFare: 2150000,
      agriNote: 'Kapasitas besar untuk pupuk & hasil kebun',
    ),
    VehicleCatalogItem(
      id: 'cdd_long',
      name: 'CDD Long / Rak Bibit',
      shortName: 'CDD Long',
      maxWeightKg: 5000,
      dimensions: '5.3 × 2.0 × 2.1 m',
      baseFare: 1050000,
      perKmRate: 5800,
      fullDayFare: 2550000,
      agriNote: 'Bak tinggi untuk bibit pohon & polibag',
    ),
    VehicleCatalogItem(
      id: 'fuso',
      name: 'Fuso Bak / Wingbox',
      shortName: 'Fuso 8 Ton',
      maxWeightKg: 8000,
      dimensions: '6.2 × 2.3 × 2.3 m',
      baseFare: 1450000,
      perKmRate: 6800,
      fullDayFare: 3400000,
      agriNote: 'Distribusi grosir antar kota & pabrik',
    ),
  ];

  BookingDraft _booking = const BookingDraft(
    pickup: 'Kebun Durian & Alpukat, Bandungan, Kab. Semarang',
    pickupLat: -7.2246,
    pickupLng: 110.3712,
    stops: [],
    stopCoords: [],
    dropoff: 'Pasar Induk Kramat Jati, Jakarta Timur',
    dropoffLat: -6.2906,
    dropoffLng: 106.8669,
    routePath: [],
    distanceKm: 380,
    durationMinutes: 380,
    selectedVehicleId: 'cde',
    roadAccess: RoadAccess.tanah,
    timeType: BookingTimeType.cepat,
    scheduleTime: 'Besok, 05:00 WIB',
    cargoType: 'Hasil Kebun / Buah & Sayur',
    weightKg: 1200,
    heightCm: 145,
    packing: 'Keranjang Plastik',
    needVentilasi: true,
    needTerpal: true,
    needPendingin: false,
    needKuli: true,
    needAsuransi: false,
    needReturnSuratJalan: true,
    useInstantFixedPrice: true,
    selectedVendorId: 'v1',
    paymentMethod: PaymentMethod.virtualAccount,
  );

  void _initRealtimeSync() {
    if (_backend.isFirebaseReady) {
      _authSub = _backend.authStateChanges().listen(
        (profile) {
          _currentUser = profile;
          notifyListeners();
        },
        onError: (_) {},
      );

      _ordersSub = _backend.watchOrders().listen(
        (cloudList) {
          _cloudOrdersSynced = true;
          _cloudOrders = cloudList;
          notifyListeners();
        },
        onError: (_) {
          _cloudOrdersSynced = false;
        },
      );
    }

    // Attempt initial real road route computation on Web
    unawaited(recalculateRealRoute());
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _ordersSub?.cancel();
    super.dispose();
  }

  // Auth Getters
  AuthUserProfile? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get isCloudSynced => _cloudOrdersSynced;
  String get accountDisplayName =>
      _currentUser?.displayName ?? 'Kelompok Tani Makmur';
  String get accountInitials {
    final parts = accountDisplayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'KT';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  // UI Getters
  AppRole get role => _role;
  int get customerTabIndex => _customerTabIndex;
  CustomerMode get customerMode => _customerMode;
  int get checkoutStep => _checkoutStep;
  int get ordersFilterTab => _ordersFilterTab;
  bool get chatOpen => _chatOpen;
  bool get docsOpen => _docsOpen;
  int get ratingGiven => _ratingGiven;
  String get reviewText => _reviewText;
  bool get reviewSubmitted => _reviewSubmitted;
  List<FleetUnit> get fleetUnits => List.unmodifiable(_fleetUnits);
  MapPickMode get mapPickMode => _mapPickMode;
  bool get isComputingRoute => _isComputingRoute;
  BookingDraft get booking => _booking;

  int get vendorTabIndex => _vendorTabIndex;
  bool get driverOnline => _driverOnline;
  int get driverActiveStep => _driverActiveStep;
  bool get pickupPhotoTaken => _pickupPhotoTaken;
  bool get epodSigned => _epodSigned;

  int get adminTabIndex => _adminTabIndex;
  OrderStatus? get adminOrderFilter => _adminOrderFilter;
  String get vendorRegionFilter => _vendorRegionFilter;
  int get simModal => _simModal;
  int get simJual => _simJual;
  int get simExtra => _simExtra;

  List<ShipmentOrder> get orders =>
      _cloudOrdersSynced && _cloudOrders.isNotEmpty
          ? _cloudOrders
          : _repository.orders;
  List<VendorPartner> get vendors => _repository.vendors;
  List<ChatMessage> get chatMessages => _repository.chatMessages;

  VehicleCatalogItem get selectedVehicle => vehicleCatalog.firstWhere(
        (v) => v.id == _booking.selectedVehicleId,
        orElse: () => vehicleCatalog[1],
      );

  VehicleCatalogItem get recommendedVehicle {
    if (_booking.weightKg <= 1000 && _booking.heightCm <= 140) {
      return vehicleCatalog[0];
    }
    if (_booking.weightKg <= 2200 && _booking.heightCm <= 170) {
      return vehicleCatalog[1];
    }
    if (_booking.heightCm > 180 && _booking.weightKg <= 5000) {
      return vehicleCatalog[3];
    }
    if (_booking.weightKg <= 4500) {
      return vehicleCatalog[2];
    }
    return vehicleCatalog[4];
  }

  bool get isOverweightForSelectedVehicle =>
      _booking.weightKg > selectedVehicle.maxWeightKg;

  PriceBreakdown calculatePriceBreakdown({
    VehicleCatalogItem? vehicle,
    double vendorFactor = 1.0,
  }) {
    final v = vehicle ?? selectedVehicle;
    final isFullDay = _booking.timeType == BookingTimeType.seharian;
    final rawBase = isFullDay ? v.fullDayFare : v.baseFare;
    final rawDist = isFullDay ? 0 : _booking.distanceKm * v.perKmRate;

    final baseFare = ((rawBase * vendorFactor) / 5000).round() * 5000;
    final distanceFare = ((rawDist * vendorFactor) / 5000).round() * 5000;
    final multiStopFee = _booking.stops.length * 125000;

    var addons = 0;
    if (_booking.needKuli) addons += 150000;
    if (_booking.needTerpal) addons += 50000;
    if (_booking.needVentilasi) addons += 75000;
    if (_booking.needPendingin) addons += 350000;
    if (_booking.needAsuransi) addons += 45000;
    if (_booking.needReturnSuratJalan) addons += 35000;

    final roadFee = _booking.roadAccess == RoadAccess.tanah
        ? 100000
        : _booking.roadAccess == RoadAccess.desa
            ? 50000
            : 0;

    return PriceBreakdown(
      baseFare: baseFare,
      distanceFare: distanceFare,
      multiStopFee: multiStopFee,
      addonsFee: addons,
      roadAccessFee: roadFee,
    );
  }

  ShipmentOrder get activeOrder => orders.firstWhere(
        (o) => o.status == OrderStatus.inTransit,
        orElse: () => orders.first,
      );

  List<ShipmentOrder> get customerActiveOrders =>
      orders.where((o) => o.status == OrderStatus.inTransit).toList();

  List<ShipmentOrder> get customerScheduledOrders =>
      orders.where((o) => o.status == OrderStatus.pendingHybrid).toList();

  List<ShipmentOrder> get customerCompletedOrders =>
      orders.where((o) => o.status == OrderStatus.completed).toList();

  List<ShipmentOrder> get openVendorOrders =>
      orders.where((o) => o.status == OrderStatus.pendingHybrid).toList();

  List<ShipmentOrder> get filteredAdminOrders => _adminOrderFilter == null
      ? orders
      : orders.where((o) => o.status == _adminOrderFilter).toList();

  List<VendorPartner> get filteredVendors => _vendorRegionFilter == 'Semua'
      ? _repository.vendors
      : _repository.vendors
          .where((v) => v.region == _vendorRegionFilter)
          .toList();

  int get totalGmv => orders.fold(0, (acc, o) => acc + o.sellPrice);
  int get totalMargin => orders.fold(0, (acc, o) => acc + o.netMargin);
  double get averageMarginPct =>
      totalGmv == 0 ? 0 : (totalMargin / totalGmv) * 100;
  int get pendingHybridCount =>
      orders.where((o) => o.status == OrderStatus.pendingHybrid).length;

  int get simProfit => _simJual - _simModal - _simExtra;
  double get simMarginPct => _simJual == 0 ? 0 : (simProfit / _simJual) * 100;

  // ================= AUTH ACTIONS =================
  Future<String?> signInWithEmail(String email, String password) async {
    try {
      _currentUser = await _backend.signInWithEmail(
        email: email,
        password: password,
      );
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    try {
      _currentUser = await _backend.registerWithEmail(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
      );
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> signInAsGuest() async {
    try {
      _currentUser = await _backend.signInAnonymously();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<void> signOut() async {
    await _backend.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // ================= MAPS & ROUTES API ACTIONS =================
  void setMapPickMode(MapPickMode mode) {
    _mapPickMode = _mapPickMode == mode ? MapPickMode.none : mode;
    notifyListeners();
  }

  Future<void> setPickupLocation(
    String address,
    double lat,
    double lng,
  ) async {
    _booking = _booking.copyWith(
      pickup: address,
      pickupLat: lat,
      pickupLng: lng,
    );
    _mapPickMode = MapPickMode.none;
    notifyListeners();
    await recalculateRealRoute();
  }

  Future<void> setDropoffLocation(
    String address,
    double lat,
    double lng,
  ) async {
    _booking = _booking.copyWith(
      dropoff: address,
      dropoffLat: lat,
      dropoffLng: lng,
    );
    _mapPickMode = MapPickMode.none;
    notifyListeners();
    await recalculateRealRoute();
  }

  Future<String?> handleMapTap(double lat, double lng) async {
    if (_mapPickMode == MapPickMode.none) return null;
    final label =
        'Pin Peta (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})';
    if (_mapPickMode == MapPickMode.pickup) {
      await setPickupLocation(label, lat, lng);
      return 'Lokasi Jemput diperbarui dari peta!';
    }
    await setDropoffLocation(label, lat, lng);
    return 'Lokasi Tujuan diperbarui dari peta!';
  }

  Future<void> recalculateRealRoute() async {
    _isComputingRoute = true;
    notifyListeners();

    final result = await computeDrivingRoute(
      originLat: _booking.pickupLat,
      originLng: _booking.pickupLng,
      destLat: _booking.dropoffLat,
      destLng: _booking.dropoffLng,
      stops: _booking.stopCoords,
    );

    _isComputingRoute = false;
    if (result != null && result.path.isNotEmpty) {
      _booking = _booking.copyWith(
        routePath: result.path,
        distanceKm: result.distanceKm,
        durationMinutes: result.durationMinutes,
      );
    }
    notifyListeners();
  }

  // ================= BOOKING & ORDER ACTIONS =================
  void setRole(AppRole role) {
    _role = role;
    notifyListeners();
  }

  void setCustomerTab(int index) {
    _customerTabIndex = index;
    notifyListeners();
  }

  void setCustomerMode(CustomerMode mode) {
    _customerMode = mode;
    notifyListeners();
  }

  void setCheckoutStep(int step) {
    _checkoutStep = step.clamp(1, 2);
    notifyListeners();
  }

  void setOrdersFilterTab(int index) {
    _ordersFilterTab = index.clamp(0, 2);
    notifyListeners();
  }

  void updateBooking(BookingDraft Function(BookingDraft) updater) {
    _booking = updater(_booking);
    notifyListeners();
  }

  void selectVehicle(String vehicleId) {
    _booking = _booking.copyWith(selectedVehicleId: vehicleId);
    notifyListeners();
  }

  void addStop([String? defaultAddress]) {
    if (_booking.stops.length >= 4) return;
    final nextNum = _booking.stops.length + 1;
    final presets = [
      ('Gudang Pengepul Kopeng, Salatiga', (-7.3948, 110.4222)),
      ('Pasar Sayur Cepogo, Boyolali', (-7.5150, 110.5280)),
      ('Terminal Agribisnis Brebes', (-6.8731, 109.0422)),
      ('Gudang Distribusi Cikarang', (-6.2615, 107.1528)),
    ];
    final preset = presets[(nextNum - 1) % presets.length];
    _booking = _booking.copyWith(
      stops: [..._booking.stops, defaultAddress ?? preset.$1],
      stopCoords: [..._booking.stopCoords, preset.$2],
      distanceKm: _booking.distanceKm + 28,
    );
    notifyListeners();
    unawaited(recalculateRealRoute());
  }

  void updateStop(int index, String value) {
    if (index < 0 || index >= _booking.stops.length) return;
    final updated = List<String>.from(_booking.stops);
    updated[index] = value;
    _booking = _booking.copyWith(stops: updated);
    notifyListeners();
  }

  void removeStop(int index) {
    if (index < 0 || index >= _booking.stops.length) return;
    final updated = List<String>.from(_booking.stops)..removeAt(index);
    final updatedCoords = List<(double, double)>.from(_booking.stopCoords);
    if (index < updatedCoords.length) {
      updatedCoords.removeAt(index);
    }
    _booking = _booking.copyWith(
      stops: updated,
      stopCoords: updatedCoords,
      distanceKm: (_booking.distanceKm - 28).clamp(40, 2000),
    );
    notifyListeners();
    unawaited(recalculateRealRoute());
  }

  String submitCustomerOrder() {
    final vendor = _repository.vendors.firstWhere(
      (v) => v.id == _booking.selectedVendorId,
      orElse: () => _repository.vendors.first,
    );
    final breakdown = calculatePriceBreakdown(
      vendorFactor: _booking.useInstantFixedPrice ? 1.0 : vendor.priceFactor,
    );
    final sell = breakdown.total;
    final modal = ((sell * 0.82) / 10000).round() * 10000;
    final newId = 'SH-2612-${86 + orders.length}';

    final tags = <String>[
      if (_booking.needVentilasi) 'Ventilasi',
      if (_booking.needTerpal) 'Terpal',
      if (_booking.needPendingin) 'Pendingin',
      if (_booking.needAsuransi) 'Asuransi',
      if (_booking.hasMultiStop) 'Multi-stop (${_booking.stops.length})',
      if (_booking.timeType == BookingTimeType.seharian) 'Seharian',
    ];

    final newOrder = ShipmentOrder(
      id: newId,
      category: _customerMode == CustomerMode.pertanian ? 'Pertanian' : 'Umum',
      commodity: '${_booking.cargoType} (${_booking.packing})',
      customer: accountDisplayName,
      pickup: _booking.pickup,
      stops: List.unmodifiable(_booking.stops),
      dropoff: _booking.dropoff,
      distanceKm: _booking.distanceKm,
      weightKg: _booking.weightKg,
      vehicle: selectedVehicle.name,
      roadAccess: _booking.roadAccess.label,
      tags: tags,
      status: OrderStatus.pendingHybrid,
      stepIndex: 2,
      vendorName: _booking.useInstantFixedPrice
          ? 'Alokasi Instan Sarana Hijau'
          : vendor.name,
      driverName: 'Mencari driver terdekat...',
      modalPrice: modal,
      sellPrice: sell,
      extraCost: breakdown.addonsFee,
      docs: const ShipmentDocs(
        doReady: true,
        suratJalan: false,
        fotoPickup: false,
        epod: false,
        beritaAcara: false,
      ),
      eta: switch (_booking.timeType) {
        BookingTimeType.cepat => 'Jemput ±35 mnt',
        BookingTimeType.terjadwal => _booking.scheduleTime,
        BookingTimeType.seharian => 'Sewa Seharian (10 Jam)',
      },
      paymentMethod: _booking.paymentMethod,
    );

    _repository.addOrder(newOrder);
    unawaited(_backend.saveOrder(newOrder).catchError((_) {}));

    _checkoutStep = 1;
    _customerTabIndex = 3;
    _ordersFilterTab = 1;
    notifyListeners();
    return newId;
  }

  void toggleChat() {
    _chatOpen = !_chatOpen;
    notifyListeners();
  }

  void toggleDocs() {
    _docsOpen = !_docsOpen;
    notifyListeners();
  }

  void sendChatMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final msg = ChatMessage(fromCustomer: true, text: trimmed, time: '14:16');
    _repository.addChatMessage(msg);
    unawaited(
      _backend
          .sendOrderChatMessage(orderId: activeOrder.id, message: msg)
          .catchError((_) {}),
    );
    notifyListeners();
  }

  void setRating(int stars) {
    _ratingGiven = stars;
    notifyListeners();
  }

  void submitReview(String text) {
    _reviewText = text.trim();
    _reviewSubmitted = true;
    notifyListeners();
  }

  void addFleetUnit({
    required String name,
    required String plateNumber,
    required String capacityLabel,
    required List<String> specs,
  }) {
    _fleetUnits.insert(
      0,
      FleetUnit(
        id: 'f${_fleetUnits.length + 1}',
        name: name.trim(),
        plateNumber: plateNumber.trim().toUpperCase(),
        capacityLabel: capacityLabel.trim(),
        specs: specs,
        verified: false,
      ),
    );
    notifyListeners();
  }

  ShipmentOrder findOrderById(String? rawId) {
    if (rawId == null || rawId.isEmpty) return activeOrder;
    final normalized = rawId.toLowerCase();
    return orders.firstWhere(
      (o) => o.id.toLowerCase() == normalized,
      orElse: () => activeOrder,
    );
  }

  void confirmRecipientDelivery({
    required String orderId,
    required String recipientName,
    required String conditionNote,
  }) {
    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        status: OrderStatus.completed,
        stepIndex: 5,
        eta: 'Diterima oleh $recipientName ($conditionNote)',
        docs: o.docs.copyWith(epod: true, beritaAcara: true),
      ),
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'status': OrderStatus.completed.name,
        'stepIndex': 5,
        'eta': 'Diterima oleh $recipientName ($conditionNote)',
        'docs.epod': true,
        'docs.beritaAcara': true,
      }).catchError((_) {}),
    );
    notifyListeners();
  }

  // Vendor / Driver actions
  void setVendorTab(int index) {
    _vendorTabIndex = index;
    notifyListeners();
  }

  void toggleDriverOnline() {
    _driverOnline = !_driverOnline;
    notifyListeners();
  }

  void acceptVendorOrder(String orderId) {
    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        status: OrderStatus.inTransit,
        stepIndex: 3,
        vendorName: 'CV Tani Express Jateng',
        driverName: 'Slamet Riyadi (H 8421 CG)',
        docs: o.docs.copyWith(suratJalan: true),
      ),
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'status': OrderStatus.inTransit.name,
        'stepIndex': 3,
        'vendorName': 'CV Tani Express Jateng',
        'driverName': 'Slamet Riyadi (H 8421 CG)',
        'docs.suratJalan': true,
      }).catchError((_) {}),
    );
    _vendorTabIndex = 1;
    _driverActiveStep = 1;
    _pickupPhotoTaken = false;
    _epodSigned = false;
    notifyListeners();
  }

  String advanceDriverStep() {
    final active = orders.where((o) => o.status == OrderStatus.inTransit);
    final activeId = active.isNotEmpty ? active.first.id : null;

    if (_driverActiveStep == 1 && !_pickupPhotoTaken) {
      _pickupPhotoTaken = true;
      if (activeId != null) {
        _repository.updateOrder(
          activeId,
          (o) => o.copyWith(docs: o.docs.copyWith(fotoPickup: true)),
        );
        unawaited(
          _backend
              .updateOrderFields(activeId, {'docs.fotoPickup': true})
              .catchError((_) {}),
        );
      }
      notifyListeners();
      return 'Foto Pickup & Cek Ventilasi/Terpal tersimpan!';
    }

    if (_driverActiveStep < 3) {
      _driverActiveStep++;
      if (activeId != null) {
        _repository.updateOrder(
          activeId,
          (o) => o.copyWith(stepIndex: (o.stepIndex + 1).clamp(0, 5)),
        );
      }
      notifyListeners();
      return 'Status pengiriman diperbarui ke tahap berikutnya.';
    }

    _epodSigned = true;
    if (activeId != null) {
      _repository.updateOrder(
        activeId,
        (o) => o.copyWith(
          status: OrderStatus.completed,
          stepIndex: 5,
          docs: o.docs.copyWith(epod: true, beritaAcara: true),
        ),
      );
      unawaited(
        _backend.updateOrderFields(activeId, {
          'status': OrderStatus.completed.name,
          'stepIndex': 5,
          'docs.epod': true,
          'docs.beritaAcara': true,
        }).catchError((_) {}),
      );
    }
    notifyListeners();
    return 'e-POD & Berita Acara terkirim! Pengiriman selesai.';
  }

  // Admin Control Tower actions
  void setAdminTab(int index) {
    _adminTabIndex = index;
    notifyListeners();
  }

  void setAdminOrderFilter(OrderStatus? status) {
    _adminOrderFilter = status;
    notifyListeners();
  }

  void setVendorRegionFilter(String region) {
    _vendorRegionFilter = region;
    notifyListeners();
  }

  void adminAssignVendor(String orderId) {
    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        status: OrderStatus.inTransit,
        stepIndex: 3,
        vendorName: 'Mitra Angkut Merapi (Assigned Hybrid)',
        driverName: 'Budi Santoso (AD 8812 KM)',
        docs: o.docs.copyWith(suratJalan: true),
      ),
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'status': OrderStatus.inTransit.name,
        'stepIndex': 3,
        'vendorName': 'Mitra Angkut Merapi (Assigned Hybrid)',
        'driverName': 'Budi Santoso (AD 8812 KM)',
        'docs.suratJalan': true,
      }).catchError((_) {}),
    );
    notifyListeners();
  }

  void verifyVendor(String vendorId) {
    _repository.verifyVendor(vendorId);
    notifyListeners();
  }

  void updateMarginSimulation({int? modal, int? extra, int? jual}) {
    if (modal != null) _simModal = modal;
    if (extra != null) _simExtra = extra;
    if (jual != null) _simJual = jual;
    notifyListeners();
  }
}
