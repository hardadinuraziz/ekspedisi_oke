import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sarana_hijau/data/repositories/logistics_repository.dart';
import 'package:sarana_hijau/data/services/firebase_backend_service.dart';
import 'package:sarana_hijau/data/services/maps_bridge.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';

enum MapPickMode { none, pickup, dropoff }

/// Shared application ViewModel (MVVM) connecting:
/// - Google Places Autocomplete & Google Routes API (real road polylines, km, ETA)
/// - Firebase Auth & Cloud Firestore real-time sync (orders, chat, vendors, master data)
/// - Separate Customer (`/`), Driver (`/#/driver`), Admin (`/#/admin`), and Recipient (`/#/track/<id>`) portals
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
  StreamSubscription<List<VendorPartner>>? _vendorsSub;
  StreamSubscription<List<ChatMessage>>? _chatSub;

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

  /// Legacy static accessor kept for compatibility; live editable list is [vehicleCatalogList].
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
      maxVolumeM3: 5.4,
      maxHeightCm: 140,
      supportsOffroad: true,
      supportsCooling: false,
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
      maxVolumeM3: 8.9,
      maxHeightCm: 170,
      supportsOffroad: true,
      supportsCooling: true,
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
      maxVolumeM3: 15.9,
      maxHeightCm: 190,
      supportsOffroad: false,
      supportsCooling: true,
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
      maxVolumeM3: 22.2,
      maxHeightCm: 210,
      supportsOffroad: false,
      supportsCooling: false,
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
      agriNote: 'Distribusi grosir antar kota & pabrik (Aspal Utama)',
      maxVolumeM3: 32.8,
      maxHeightCm: 230,
      supportsOffroad: false,
      supportsCooling: true,
    ),
  ];

  static const List<(double, double)> _defaultTransJavaRoute = [
    (-7.2246, 110.3712), // Bandungan, Kab. Semarang
    (-7.2450, 110.4320), // Bawen
    (-7.1360, 110.4050), // Ungaran
    (-7.0051, 110.4381), // Semarang
    (-6.9667, 110.2030), // Kendal / Kaliwungu
    (-6.9150, 109.7300), // Batang
    (-6.8900, 109.6750), // Pekalongan
    (-6.8950, 109.3800), // Pemalang
    (-6.8797, 109.1256), // Tegal
    (-6.8731, 109.0422), // Brebes
    (-6.7320, 108.5523), // Cirebon
    (-6.7060, 108.4200), // Palimanan
    (-6.6250, 108.2200), // Majalengka / Tol Cipali
    (-6.5450, 107.9000), // Subang / Tol Cipali
    (-6.4500, 107.4600), // Cikampek
    (-6.3400, 107.1800), // Cikarang
    (-6.2500, 106.9900), // Bekasi
    (-6.2906, 106.8669), // Pasar Induk Kramat Jati, Jakarta Timur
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
    routePath: _defaultTransJavaRoute,
    distanceKm: 445,
    durationMinutes: 375,
    selectedVehicleId: 'cde',
    roadAccess: RoadAccess.tanah,
    timeType: BookingTimeType.cepat,
    scheduleTime: 'Besok, 05:00 WIB',
    cargoType: 'Hasil Kebun / Buah & Sayur',
    weightKg: 1200,
    quantity: 28,
    quantityUnit: 'Keranjang',
    lengthCm: 220,
    widthCm: 150,
    heightCm: 145,
    cargoCondition: CargoCondition.segar,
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
          _ordersSub?.cancel();
          _vendorsSub?.cancel();
          _chatSub?.cancel();
          if (profile != null) {
            _ordersSub = _backend.watchOrders(role: profile.role).listen(
              (cloudList) {
                _cloudOrdersSynced = true;
                _cloudOrders = cloudList;
                notifyListeners();
              },
              onError: (_) {
                _cloudOrdersSynced = false;
              },
            );
            _vendorsSub = _backend.watchVendors().listen(
              (cloudVendors) {
                if (cloudVendors.isNotEmpty) {
                  _repository.replaceVendors(cloudVendors);
                  notifyListeners();
                }
              },
              onError: (_) {},
            );
            _watchActiveOrderChat(activeOrder.id);
          } else {
            _cloudOrdersSynced = false;
            _cloudOrders = const [];
          }
          notifyListeners();
        },
        onError: (_) {},
      );
    }

    unawaited(recalculateRealRoute());
  }

  void _watchActiveOrderChat(String orderId) {
    _chatSub?.cancel();
    if (!_backend.isFirebaseReady) return;
    _chatSub = _backend.watchOrderMessages(orderId).listen(
      (messages) {
        if (messages.isNotEmpty) {
          _repository.replaceChatMessages(messages);
          notifyListeners();
        }
      },
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _ordersSub?.cancel();
    _vendorsSub?.cancel();
    _chatSub?.cancel();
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

  List<VehicleCatalogItem> get vehicleCatalogList => _repository.vehicles;
  List<CommodityCatalogItem> get commodities => _repository.commodities;
  List<CommodityCatalogItem> get activeModeCommodities {
    final cat = _customerMode == CustomerMode.pertanian ? 'Pertanian' : 'Umum';
    final filtered =
        _repository.commodities.where((c) => c.category == cat).toList();
    return filtered.isEmpty ? _repository.commodities : filtered;
  }

  List<AppUserAccount> get userAccounts => _repository.users;
  List<OrderIssue> get issues => _repository.issues;
  int get openIssuesCount =>
      _repository.issues.where((i) => i.status == 'open').length;

  List<AppNotificationItem> get notifications => _repository.notifications;
  int get unreadNotificationCount =>
      _repository.notifications.where((n) => !n.read).length;

  List<ShipmentOrder> get orders =>
      _cloudOrdersSynced && _cloudOrders.isNotEmpty
          ? _cloudOrders
          : _repository.orders;
  List<VendorPartner> get vendors => _repository.vendors;
  List<ChatMessage> get chatMessages => _repository.chatMessages;

  VehicleCatalogItem get selectedVehicle => vehicleCatalogList.firstWhere(
        (v) => v.id == _booking.selectedVehicleId,
        orElse: () => vehicleCatalogList[1],
      );

  /// Slide 8 Smart Vehicle Recommendation:
  /// Considers weight (kg), volume (m³), height (cm), road access (kebun/desa/aspal),
  /// and cargo characteristics (bibit tinggi, pendingin/reefer).
  VehicleCatalogItem get recommendedVehicle {
    final catalog = vehicleCatalogList;
    final w = _booking.weightKg;
    final vol = _booking.volumeM3;
    final h = _booking.heightCm;
    final isNarrowRoad = _booking.roadAccess == RoadAccess.tanah ||
        _booking.roadAccess == RoadAccess.desa;

    // 1. Live seedlings / tall cargo need tall open rack (CDD Long) when height > 175cm
    if ((_booking.cargoCondition == CargoCondition.bibitHidup || h > 175) &&
        w <= 5000 &&
        h <= 210 &&
        !_booking.needPendingin) {
      return catalog.firstWhere(
        (v) => v.id == 'cdd_long',
        orElse: () => catalog[3],
      );
    }

    // 2. Filter vehicles matching capacity (weight, volume, height, cooling)
    final candidates = catalog.where((v) {
      final fitsWeight = w <= v.maxWeightKg;
      final fitsVol = vol <= v.maxVolumeM3;
      final fitsHeight = h <= v.maxHeightCm;
      final fitsCooling = !_booking.needPendingin || v.supportsCooling;
      return fitsWeight && fitsVol && fitsHeight && fitsCooling;
    }).toList();

    if (candidates.isEmpty) {
      return catalog.last;
    }

    // 3. Prefer offroad-capable vehicles for dirt/village farm roads
    if (isNarrowRoad) {
      final offroad = candidates.where((v) => v.supportsOffroad).toList();
      if (offroad.isNotEmpty) return offroad.first;
    }

    return candidates.first;
  }

  /// Explains why [recommendedVehicle] was selected (Slide 8).
  String get recommendationReason {
    final v = recommendedVehicle;
    final parts = <String>[
      'Berat ${_booking.weightKg} kg',
      'Vol ${_booking.volumeM3.toStringAsFixed(1)} m³',
      'Tinggi ${_booking.heightCm} cm',
    ];
    if (_booking.roadAccess != RoadAccess.aspal) {
      parts.add(_booking.roadAccess.label);
    }
    if (_booking.needPendingin) {
      parts.add('Mendukung Pendingin/Reefer');
    } else if (_booking.cargoCondition == CargoCondition.bibitHidup) {
      parts.add('Aman untuk Bibit Hidup');
    }
    return '${v.shortName} disarankan • ${parts.join(' • ')}';
  }

  bool get isOverweightForSelectedVehicle =>
      _booking.weightKg > selectedVehicle.maxWeightKg;

  bool get isOverVolumeOrHeightForSelectedVehicle =>
      _booking.volumeM3 > selectedVehicle.maxVolumeM3 ||
      _booking.heightCm > selectedVehicle.maxHeightCm;

  bool get isRoadWarningForSelectedVehicle =>
      _booking.roadAccess == RoadAccess.tanah &&
      !selectedVehicle.supportsOffroad;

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

  String _nowTimeLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }

  void pushNotification(String title, String body) {
    _repository.addNotification(
      AppNotificationItem(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        time: _nowTimeLabel(),
        read: false,
      ),
    );
  }

  void markAllNotificationsRead() {
    _repository.markAllNotificationsRead();
    notifyListeners();
  }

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

  /// Slide 6: Switching between Pengiriman Pertanian and Pengiriman Umum
  /// adapts default cargo type, condition, and packing automatically.
  void setCustomerMode(CustomerMode mode) {
    _customerMode = mode;
    if (mode == CustomerMode.umum) {
      _booking = _booking.copyWith(
        cargoType: 'Barang Dagangan / Grosir',
        cargoCondition: CargoCondition.kering,
        packing: 'Kardus / Palet',
        quantityUnit: 'Koli',
        needVentilasi: false,
      );
    } else {
      _booking = _booking.copyWith(
        cargoType: 'Hasil Kebun / Buah & Sayur',
        cargoCondition: CargoCondition.segar,
        packing: 'Keranjang Plastik',
        quantityUnit: 'Keranjang',
        needVentilasi: true,
      );
    }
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
      '${_booking.quantity} ${_booking.quantityUnit}',
      '${_booking.volumeM3.toStringAsFixed(1)} m³',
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
      pickupLat: _booking.pickupLat,
      pickupLng: _booking.pickupLng,
      dropoffLat: _booking.dropoffLat,
      dropoffLng: _booking.dropoffLng,
      distanceKm: _booking.distanceKm,
      weightKg: _booking.weightKg,
      quantity: _booking.quantity,
      quantityUnit: _booking.quantityUnit,
      lengthCm: _booking.lengthCm,
      widthCm: _booking.widthCm,
      heightCm: _booking.heightCm,
      cargoCondition: _booking.cargoCondition.label,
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
    pushNotification(
      'Order Baru Dibuat • $newId',
      '${newOrder.commodity} (${newOrder.weightKg} kg) menunggu konfirmasi/bidding vendor.',
    );
    unawaited(_backend.saveOrder(newOrder).catchError((_) {}));

    _checkoutStep = 1;
    _customerTabIndex = 3;
    _ordersFilterTab = 1;
    notifyListeners();
    return newId;
  }

  void toggleChat() {
    _chatOpen = !_chatOpen;
    if (_chatOpen) {
      _watchActiveOrderChat(activeOrder.id);
    }
    notifyListeners();
  }

  void toggleDocs() {
    _docsOpen = !_docsOpen;
    notifyListeners();
  }

  void sendChatMessage(String text, {bool fromCustomer = true}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final msg = ChatMessage(
      fromCustomer: fromCustomer,
      text: trimmed,
      time: _nowTimeLabel().replaceAll(' WIB', ''),
    );
    _repository.addChatMessage(msg);
    pushNotification(
      fromCustomer
          ? 'Pesan Baru ke Driver (${activeOrder.id})'
          : 'Pesan Baru dari Driver (${activeOrder.id})',
      trimmed,
    );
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

  void submitReview(String text, {String? orderId}) {
    _reviewText = text.trim();
    _reviewSubmitted = true;
    final targetId = orderId ??
        (customerCompletedOrders.isNotEmpty
            ? customerCompletedOrders.first.id
            : null);
    if (targetId != null && _ratingGiven > 0) {
      _repository.updateOrder(
        targetId,
        (o) => o.copyWith(rating: _ratingGiven, reviewNote: _reviewText),
      );
      unawaited(
        _backend.updateOrderFields(targetId, {
          'rating': _ratingGiven,
          'reviewNote': _reviewText,
        }).catchError((_) {}),
      );
      pushNotification(
        'Rating Terkirim • $targetId',
        'Customer memberi ★$_ratingGiven untuk layanan pengiriman.',
      );
    }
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
    pushNotification(
      'Armada Baru Didaftarkan',
      '$name ($plateNumber) menunggu verifikasi Admin.',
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
    bool signed = true,
  }) {
    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        status: OrderStatus.completed,
        stepIndex: 5,
        eta: 'Diterima oleh $recipientName ($conditionNote)',
        recipientName: recipientName,
        epodNote: conditionNote,
        epodSigned: signed,
        docs: o.docs.copyWith(epod: true, beritaAcara: true),
      ),
    );
    pushNotification(
      'e-POD Dikonfirmasi Penerima • $orderId',
      'Diterima oleh $recipientName ($conditionNote).',
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'status': OrderStatus.completed.name,
        'stepIndex': 5,
        'eta': 'Diterima oleh $recipientName ($conditionNote)',
        'recipientName': recipientName,
        'epodNote': conditionNote,
        'epodSigned': signed,
        'docs.epod': true,
        'docs.beritaAcara': true,
      }).catchError((_) {}),
    );
    notifyListeners();
  }

  // ================= VENDOR / DRIVER & BIDDING ACTIONS =================
  void setVendorTab(int index) {
    _vendorTabIndex = index;
    notifyListeners();
  }

  void toggleDriverOnline() {
    _driverOnline = !_driverOnline;
    notifyListeners();
  }

  /// Slide 8 & 10: Vendor submits a competitive price bid on an open order.
  void submitVendorBid({
    required String orderId,
    required int offerPrice,
    required String vehicle,
    required String etaPickup,
    required String note,
    String vendorId = 'v1',
    String vendorName = 'CV Tani Express Jateng',
  }) {
    final bid = VendorBid(
      id: 'bid-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      vendorId: vendorId,
      vendorName: vendorName,
      vehicle: vehicle.trim(),
      offerPrice: offerPrice,
      etaPickup: etaPickup.trim(),
      note: note.trim(),
      createdAtLabel: _nowTimeLabel(),
    );

    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(bids: [bid, ...o.bids]),
    );
    pushNotification(
      'Penawaran Baru • $orderId',
      '$vendorName mengajukan tarif Rp $offerPrice ($vehicle).',
    );

    final updatedOrder = findOrderById(orderId);
    unawaited(
      _backend.updateOrderFields(orderId, {
        'bids': updatedOrder.bids
            .map(
              (b) => {
                'id': b.id,
                'orderId': b.orderId,
                'vendorId': b.vendorId,
                'vendorName': b.vendorName,
                'vehicle': b.vehicle,
                'offerPrice': b.offerPrice,
                'etaPickup': b.etaPickup,
                'note': b.note,
                'createdAtLabel': b.createdAtLabel,
                'status': b.status,
              },
            )
            .toList(),
      }).catchError((_) {}),
    );
    notifyListeners();
  }

  /// Accepts a vendor bid (usable by Customer or Admin Hybrid Control).
  void acceptVendorBid({
    required String orderId,
    required String bidId,
    String approvedBy = 'Customer',
  }) {
    final order = findOrderById(orderId);
    final targetBid = order.bids.firstWhere(
      (b) => b.id == bidId,
      orElse: () => order.bids.first,
    );
    final updatedBids = order.bids
        .map(
          (b) => b.copyWith(
            status: b.id == targetBid.id ? 'accepted' : 'rejected',
          ),
        )
        .toList();
    final newModal = ((targetBid.offerPrice * 0.84) / 10000).round() * 10000;

    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        status: OrderStatus.inTransit,
        stepIndex: 3,
        vendorName: targetBid.vendorName,
        driverName: 'Driver ${targetBid.vendorName} (Siap Jemput)',
        vehicle: targetBid.vehicle,
        sellPrice: targetBid.offerPrice,
        modalPrice: newModal,
        eta: 'Jemput ${targetBid.etaPickup} • Disetujui $approvedBy',
        docs: o.docs.copyWith(suratJalan: true),
        bids: updatedBids,
      ),
    );
    pushNotification(
      'Penawaran Disetujui • $orderId',
      '${targetBid.vendorName} terpilih oleh $approvedBy.',
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'status': OrderStatus.inTransit.name,
        'stepIndex': 3,
        'vendorName': targetBid.vendorName,
        'driverName': 'Driver ${targetBid.vendorName} (Siap Jemput)',
        'vehicle': targetBid.vehicle,
        'sellPrice': targetBid.offerPrice,
        'modalPrice': newModal,
        'docs.suratJalan': true,
      }).catchError((_) {}),
    );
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
    pushNotification(
      'Driver Menerima Tugas • $orderId',
      'Slamet Riyadi (CV Tani Express Jateng) menuju lokasi jemput.',
    );
    if (_currentUser != null) {
      unawaited(
        _backend.updateOrderFields(orderId, {
          'driverUid': _currentUser!.uid,
          'status': OrderStatus.inTransit.name,
          'stepIndex': 3,
          'vendorName': 'CV Tani Express Jateng',
          'driverName': 'Slamet Riyadi (H 8421 CG)',
          'docs.suratJalan': true,
        }).catchError((_) {}),
      );
    }
    _vendorTabIndex = 1;
    _driverActiveStep = 1;
    _pickupPhotoTaken = false;
    _epodSigned = false;
    notifyListeners();
  }

  String advanceDriverStep({
    String? photoNote,
    String? recipientName,
    String? conditionNote,
    bool hasSignature = false,
  }) {
    final active = orders.where((o) => o.status == OrderStatus.inTransit);
    final activeId = active.isNotEmpty ? active.first.id : null;

    if (_driverActiveStep == 1 && !_pickupPhotoTaken) {
      _pickupPhotoTaken = true;
      final label = (photoNote != null && photoNote.trim().isNotEmpty)
          ? '${photoNote.trim()} (${_nowTimeLabel()})'
          : 'Foto muatan kebun + cek ventilasi/terpal (${_nowTimeLabel()})';
      if (activeId != null) {
        _repository.updateOrder(
          activeId,
          (o) => o.copyWith(
            pickupPhotoLabel: label,
            docs: o.docs.copyWith(fotoPickup: true),
          ),
        );
        pushNotification('Foto Pickup Terunggah • $activeId', label);
        unawaited(
          _backend.updateOrderFields(activeId, {
            'pickupPhotoLabel': label,
            'docs.fotoPickup': true,
          }).catchError((_) {}),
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
        pushNotification(
          'Update Perjalanan • $activeId',
          'Armada melanjutkan ke tahap berikutnya.',
        );
      }
      notifyListeners();
      return 'Status pengiriman diperbarui ke tahap berikutnya.';
    }

    _epodSigned = hasSignature || true;
    final cleanRecipient = (recipientName != null && recipientName.trim().isNotEmpty)
        ? recipientName.trim()
        : 'Penerima di Tujuan';
    final cleanNote = (conditionNote != null && conditionNote.trim().isNotEmpty)
        ? conditionNote.trim()
        : 'Barang tiba lengkap & segar';
    if (activeId != null) {
      _repository.updateOrder(
        activeId,
        (o) => o.copyWith(
          status: OrderStatus.completed,
          stepIndex: 5,
          recipientName: cleanRecipient,
          epodNote: cleanNote,
          epodSigned: _epodSigned,
          eta: 'Diterima oleh $cleanRecipient ($cleanNote)',
          docs: o.docs.copyWith(epod: true, beritaAcara: true),
        ),
      );
      pushNotification(
        'e-POD & Berita Acara Terbit • $activeId',
        'Diterima oleh $cleanRecipient — $cleanNote.',
      );
      unawaited(
        _backend.updateOrderFields(activeId, {
          'status': OrderStatus.completed.name,
          'stepIndex': 5,
          'recipientName': cleanRecipient,
          'epodNote': cleanNote,
          'epodSigned': _epodSigned,
          'eta': 'Diterima oleh $cleanRecipient ($cleanNote)',
          'docs.epod': true,
          'docs.beritaAcara': true,
        }).catchError((_) {}),
      );
    }
    notifyListeners();
    return 'e-POD & Berita Acara terkirim! Pengiriman selesai.';
  }

  // ================= ADMIN CONTROL TOWER & MASTER DATA =================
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

  /// Slide 9: Dynamic Admin Hybrid Dispatch & Override (choose vendor, driver, vehicle).
  void adminAssignVendor(
    String orderId, {
    String? vendorId,
    String? driverName,
    String? vehicleOverride,
    String? exceptionNote,
  }) {
    final chosenVendor = vendorId != null
        ? _repository.vendors.firstWhere(
            (v) => v.id == vendorId,
            orElse: () => _repository.vendors[1],
          )
        : _repository.vendors[1];
    final assignedDriver = (driverName != null && driverName.trim().isNotEmpty)
        ? driverName.trim()
        : 'Budi Santoso (AD 8812 KM)';
    final vendorLabel = (exceptionNote != null && exceptionNote.trim().isNotEmpty)
        ? '${chosenVendor.name} (Hybrid: ${exceptionNote.trim()})'
        : '${chosenVendor.name} (Assigned Hybrid)';

    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        status: OrderStatus.inTransit,
        stepIndex: 3,
        vendorName: vendorLabel,
        driverName: assignedDriver,
        vehicle: (vehicleOverride != null && vehicleOverride.trim().isNotEmpty)
            ? vehicleOverride.trim()
            : o.vehicle,
        docs: o.docs.copyWith(suratJalan: true),
      ),
    );
    pushNotification(
      'Hybrid Dispatch Admin • $orderId',
      'Ditugaskan ke ${chosenVendor.name} ($assignedDriver).',
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'status': OrderStatus.inTransit.name,
        'stepIndex': 3,
        'vendorName': vendorLabel,
        'driverName': assignedDriver,
        if (vehicleOverride != null && vehicleOverride.trim().isNotEmpty)
          'vehicle': vehicleOverride.trim(),
        'docs.suratJalan': true,
      }).catchError((_) {}),
    );
    notifyListeners();
  }

  /// Slide 8 & 10 (Fase 5): Direct per-order edit of modal, extra cost, and sell price.
  void adminUpdateOrderFinancials({
    required String orderId,
    required int modalPrice,
    required int extraCost,
    required int sellPrice,
  }) {
    _repository.updateOrder(
      orderId,
      (o) => o.copyWith(
        modalPrice: modalPrice,
        extraCost: extraCost,
        sellPrice: sellPrice,
      ),
    );
    pushNotification(
      'Biaya & Margin Diperbarui • $orderId',
      'Modal Rp $modalPrice • Tambahan Rp $extraCost • Jual Rp $sellPrice.',
    );
    unawaited(
      _backend.updateOrderFields(orderId, {
        'modalPrice': modalPrice,
        'extraCost': extraCost,
        'sellPrice': sellPrice,
      }).catchError((_) {}),
    );
    notifyListeners();
  }

  void verifyVendor(String vendorId) {
    _repository.verifyVendor(vendorId);
    unawaited(
      _backend
          .updateVendorFields(vendorId, {'verified': true}).catchError((_) {}),
    );
    notifyListeners();
  }

  void toggleVendorAvailability(String vendorId) {
    _repository.toggleVendorAvailability(vendorId);
    final v = _repository.vendors.firstWhere((e) => e.id == vendorId);
    unawaited(
      _backend.updateVendorFields(
        vendorId,
        {'available': v.available},
      ).catchError((_) {}),
    );
    notifyListeners();
  }

  void addVendor(VendorPartner vendor) {
    _repository.addVendor(vendor);
    pushNotification(
      'Vendor Baru Ditambahkan',
      '${vendor.name} (${vendor.region}) masuk database mitra.',
    );
    unawaited(_backend.saveVendor(vendor).catchError((_) {}));
    notifyListeners();
  }

  void verifyUserAccount(String uid) {
    _repository.verifyUser(uid);
    unawaited(_backend.verifyUserAccount(uid).catchError((_) {}));
    notifyListeners();
  }

  void reportOrderIssue({
    required String orderId,
    required String reporter,
    required String category,
    required String description,
  }) {
    final issue = OrderIssue(
      id: 'ISS-${(_repository.issues.length + 1).toString().padLeft(2, '0')}',
      orderId: orderId,
      reporter: reporter,
      category: category,
      description: description.trim(),
      status: 'open',
      createdAtLabel: 'Hari ini, ${_nowTimeLabel()}',
    );
    _repository.addIssue(issue);
    pushNotification(
      'Kendala Baru Dilaporkan • $orderId',
      '$category: ${issue.description}',
    );
    unawaited(_backend.saveIssue(issue).catchError((_) {}));
    notifyListeners();
  }

  void resolveOrderIssue(String issueId, String resolutionNote) {
    final note = resolutionNote.trim().isEmpty
        ? 'Ditangani oleh tim operasional Sarana Hijau'
        : resolutionNote.trim();
    _repository.resolveIssue(issueId, note);
    final resolved = _repository.issues.firstWhere((i) => i.id == issueId);
    pushNotification('Kendala Selesai • ${resolved.orderId}', note);
    unawaited(_backend.resolveIssue(issueId, note).catchError((_) {}));
    notifyListeners();
  }

  void saveVehicleTariff(VehicleCatalogItem updated) {
    _repository.saveVehicle(updated);
    unawaited(_backend.saveVehicleCatalog(updated).catchError((_) {}));
    notifyListeners();
  }

  void addCommodity(CommodityCatalogItem item) {
    _repository.addCommodity(item);
    unawaited(_backend.saveCommodityCatalog(item).catchError((_) {}));
    notifyListeners();
  }

  void updateMarginSimulation({int? modal, int? extra, int? jual}) {
    if (modal != null) _simModal = modal;
    if (extra != null) _simExtra = extra;
    if (jual != null) _simJual = jual;
    notifyListeners();
  }
}
