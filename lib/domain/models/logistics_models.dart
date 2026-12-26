enum AppRole { customer, vendor, admin, design }

enum CustomerMode { pertanian, umum }

enum CargoCondition {
  segar('Segar / Mudah Busuk'),
  bibitHidup('Bibit / Tanaman Hidup'),
  kering('Kering / Karungan'),
  fragile('Fragile / Mudah Pecah');

  const CargoCondition(this.label);
  final String label;
}

enum BookingTimeType {
  cepat('Cepat', 'Jemput ±35 mnt'),
  terjadwal('Terjadwal', 'Pilih tanggal & jam'),
  seharian('Seharian', 'Sewa 10 jam / multi-rute');

  const BookingTimeType(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum PaymentMethod {
  tunai('Tunai di Lokasi'),
  virtualAccount('Transfer Virtual Account'),
  invoiceBisnis('Invoice Bisnis (Tempo 14 Hari)');

  const PaymentMethod(this.label);
  final String label;
}

enum RoadAccess {
  tanah('Jalan Tanah / Kebun'),
  desa('Jalan Desa Sempit'),
  aspal('Aspal Utama');

  const RoadAccess(this.label);
  final String label;
}

enum OrderStatus {
  pendingHybrid('Terjadwal / Konfirmasi'),
  inTransit('Dalam Perjalanan'),
  completed('Selesai • e-POD');

  const OrderStatus(this.label);
  final String label;
}

class VehicleCatalogItem {
  const VehicleCatalogItem({
    required this.id,
    required this.name,
    required this.shortName,
    required this.maxWeightKg,
    required this.dimensions,
    required this.baseFare,
    required this.perKmRate,
    required this.fullDayFare,
    required this.agriNote,
    this.maxVolumeM3 = 6.0,
    this.maxHeightCm = 170,
    this.supportsOffroad = true,
    this.supportsCooling = false,
  });

  final String id;
  final String name;
  final String shortName;
  final int maxWeightKg;
  final String dimensions;
  final int baseFare;
  final int perKmRate;
  final int fullDayFare;
  final String agriNote;
  final double maxVolumeM3;
  final int maxHeightCm;
  final bool supportsOffroad;
  final bool supportsCooling;

  VehicleCatalogItem copyWith({
    String? name,
    String? shortName,
    int? maxWeightKg,
    String? dimensions,
    int? baseFare,
    int? perKmRate,
    int? fullDayFare,
    String? agriNote,
    double? maxVolumeM3,
    int? maxHeightCm,
    bool? supportsOffroad,
    bool? supportsCooling,
  }) {
    return VehicleCatalogItem(
      id: id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      maxWeightKg: maxWeightKg ?? this.maxWeightKg,
      dimensions: dimensions ?? this.dimensions,
      baseFare: baseFare ?? this.baseFare,
      perKmRate: perKmRate ?? this.perKmRate,
      fullDayFare: fullDayFare ?? this.fullDayFare,
      agriNote: agriNote ?? this.agriNote,
      maxVolumeM3: maxVolumeM3 ?? this.maxVolumeM3,
      maxHeightCm: maxHeightCm ?? this.maxHeightCm,
      supportsOffroad: supportsOffroad ?? this.supportsOffroad,
      supportsCooling: supportsCooling ?? this.supportsCooling,
    );
  }
}

class PriceBreakdown {
  const PriceBreakdown({
    required this.baseFare,
    required this.distanceFare,
    required this.multiStopFee,
    required this.addonsFee,
    required this.roadAccessFee,
  });

  final int baseFare;
  final int distanceFare;
  final int multiStopFee;
  final int addonsFee;
  final int roadAccessFee;

  int get total =>
      baseFare + distanceFare + multiStopFee + addonsFee + roadAccessFee;
}

class ShipmentDocs {
  const ShipmentDocs({
    required this.doReady,
    required this.suratJalan,
    required this.fotoPickup,
    required this.epod,
    required this.beritaAcara,
  });

  final bool doReady;
  final bool suratJalan;
  final bool fotoPickup;
  final bool epod;
  final bool beritaAcara;

  ShipmentDocs copyWith({
    bool? doReady,
    bool? suratJalan,
    bool? fotoPickup,
    bool? epod,
    bool? beritaAcara,
  }) {
    return ShipmentDocs(
      doReady: doReady ?? this.doReady,
      suratJalan: suratJalan ?? this.suratJalan,
      fotoPickup: fotoPickup ?? this.fotoPickup,
      epod: epod ?? this.epod,
      beritaAcara: beritaAcara ?? this.beritaAcara,
    );
  }
}

class VendorBid {
  const VendorBid({
    required this.id,
    required this.orderId,
    required this.vendorId,
    required this.vendorName,
    required this.vehicle,
    required this.offerPrice,
    required this.etaPickup,
    required this.note,
    required this.createdAtLabel,
    this.status = 'pending',
  });

  final String id;
  final String orderId;
  final String vendorId;
  final String vendorName;
  final String vehicle;
  final int offerPrice;
  final String etaPickup;
  final String note;
  final String createdAtLabel;
  final String status; // 'pending' | 'accepted' | 'rejected'

  VendorBid copyWith({String? status}) {
    return VendorBid(
      id: id,
      orderId: orderId,
      vendorId: vendorId,
      vendorName: vendorName,
      vehicle: vehicle,
      offerPrice: offerPrice,
      etaPickup: etaPickup,
      note: note,
      createdAtLabel: createdAtLabel,
      status: status ?? this.status,
    );
  }
}

class ShipmentOrder {
  const ShipmentOrder({
    required this.id,
    required this.category,
    required this.commodity,
    required this.customer,
    required this.pickup,
    required this.dropoff,
    required this.distanceKm,
    required this.weightKg,
    required this.vehicle,
    required this.roadAccess,
    required this.tags,
    required this.status,
    required this.stepIndex,
    required this.vendorName,
    required this.driverName,
    required this.modalPrice,
    required this.sellPrice,
    required this.extraCost,
    required this.docs,
    required this.eta,
    this.stops = const [],
    this.paymentMethod = PaymentMethod.virtualAccount,
    this.quantity = 1,
    this.quantityUnit = 'Keranjang',
    this.lengthCm = 200,
    this.widthCm = 140,
    this.heightCm = 140,
    this.cargoCondition = 'Segar / Mudah Busuk',
    this.pickupLat = -7.2246,
    this.pickupLng = 110.3712,
    this.dropoffLat = -6.2906,
    this.dropoffLng = 106.8669,
    this.rating = 0,
    this.reviewNote = '',
    this.recipientName = '',
    this.epodNote = '',
    this.epodSigned = false,
    this.pickupPhotoLabel = '',
    this.bids = const [],
  });

  final String id;
  final String category;
  final String commodity;
  final String customer;
  final String pickup;
  final String dropoff;
  final List<String> stops;
  final int distanceKm;
  final int weightKg;
  final String vehicle;
  final String roadAccess;
  final List<String> tags;
  final OrderStatus status;
  final int stepIndex; // 0..5
  final String vendorName;
  final String driverName;
  final int modalPrice;
  final int sellPrice;
  final int extraCost;
  final ShipmentDocs docs;
  final String eta;
  final PaymentMethod paymentMethod;
  final int quantity;
  final String quantityUnit;
  final int lengthCm;
  final int widthCm;
  final int heightCm;
  final String cargoCondition;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final int rating;
  final String reviewNote;
  final String recipientName;
  final String epodNote;
  final bool epodSigned;
  final String pickupPhotoLabel;
  final List<VendorBid> bids;

  double get volumeM3 => (lengthCm * widthCm * heightCm) / 1000000.0;

  int get netMargin => sellPrice - modalPrice - extraCost;

  double get marginPercent => sellPrice == 0 ? 0 : (netMargin / sellPrice) * 100;

  ShipmentOrder copyWith({
    String? vehicle,
    OrderStatus? status,
    int? stepIndex,
    String? vendorName,
    String? driverName,
    int? modalPrice,
    int? sellPrice,
    int? extraCost,
    ShipmentDocs? docs,
    String? eta,
    int? rating,
    String? reviewNote,
    String? recipientName,
    String? epodNote,
    bool? epodSigned,
    String? pickupPhotoLabel,
    List<VendorBid>? bids,
  }) {
    return ShipmentOrder(
      id: id,
      category: category,
      commodity: commodity,
      customer: customer,
      pickup: pickup,
      dropoff: dropoff,
      stops: stops,
      distanceKm: distanceKm,
      weightKg: weightKg,
      vehicle: vehicle ?? this.vehicle,
      roadAccess: roadAccess,
      tags: tags,
      status: status ?? this.status,
      stepIndex: stepIndex ?? this.stepIndex,
      vendorName: vendorName ?? this.vendorName,
      driverName: driverName ?? this.driverName,
      modalPrice: modalPrice ?? this.modalPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      extraCost: extraCost ?? this.extraCost,
      docs: docs ?? this.docs,
      eta: eta ?? this.eta,
      paymentMethod: paymentMethod,
      quantity: quantity,
      quantityUnit: quantityUnit,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
      cargoCondition: cargoCondition,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      dropoffLat: dropoffLat,
      dropoffLng: dropoffLng,
      rating: rating ?? this.rating,
      reviewNote: reviewNote ?? this.reviewNote,
      recipientName: recipientName ?? this.recipientName,
      epodNote: epodNote ?? this.epodNote,
      epodSigned: epodSigned ?? this.epodSigned,
      pickupPhotoLabel: pickupPhotoLabel ?? this.pickupPhotoLabel,
      bids: bids ?? this.bids,
    );
  }
}

class VendorPartner {
  const VendorPartner({
    required this.id,
    required this.name,
    required this.region,
    required this.pool,
    required this.fleet,
    required this.rating,
    required this.trips,
    required this.specialization,
    required this.priceFactor,
    required this.etaPickup,
    required this.verified,
    this.coverageArea = 'Lintas Provinsi (hingga 500 km)',
    this.available = true,
  });

  final String id;
  final String name;
  final String region;
  final String pool;
  final String fleet;
  final double rating;
  final int trips;
  final String specialization;
  final double priceFactor;
  final String etaPickup;
  final bool verified;
  final String coverageArea;
  final bool available;

  VendorPartner copyWith({
    bool? verified,
    bool? available,
    String? coverageArea,
    String? fleet,
    String? etaPickup,
  }) {
    return VendorPartner(
      id: id,
      name: name,
      region: region,
      pool: pool,
      fleet: fleet ?? this.fleet,
      rating: rating,
      trips: trips,
      specialization: specialization,
      priceFactor: priceFactor,
      etaPickup: etaPickup ?? this.etaPickup,
      verified: verified ?? this.verified,
      coverageArea: coverageArea ?? this.coverageArea,
      available: available ?? this.available,
    );
  }
}

class BookingDraft {
  const BookingDraft({
    required this.pickup,
    required this.pickupLat,
    required this.pickupLng,
    required this.stops,
    required this.stopCoords,
    required this.dropoff,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.routePath,
    required this.distanceKm,
    required this.durationMinutes,
    required this.selectedVehicleId,
    required this.roadAccess,
    required this.timeType,
    required this.scheduleTime,
    required this.cargoType,
    required this.weightKg,
    required this.heightCm,
    required this.packing,
    required this.needVentilasi,
    required this.needTerpal,
    required this.needPendingin,
    required this.needKuli,
    required this.needAsuransi,
    required this.needReturnSuratJalan,
    required this.useInstantFixedPrice,
    required this.selectedVendorId,
    required this.paymentMethod,
    this.quantity = 28,
    this.quantityUnit = 'Keranjang',
    this.lengthCm = 220,
    this.widthCm = 150,
    this.cargoCondition = CargoCondition.segar,
  });

  final String pickup;
  final double pickupLat;
  final double pickupLng;
  final List<String> stops;
  final List<(double, double)> stopCoords;
  final String dropoff;
  final double dropoffLat;
  final double dropoffLng;
  final List<(double, double)> routePath;
  final int distanceKm;
  final int durationMinutes;
  final String selectedVehicleId;
  final RoadAccess roadAccess;
  final BookingTimeType timeType;
  final String scheduleTime;
  final String cargoType;
  final int weightKg;
  final int quantity;
  final String quantityUnit;
  final int lengthCm;
  final int widthCm;
  final int heightCm;
  final CargoCondition cargoCondition;
  final String packing;
  final bool needVentilasi;
  final bool needTerpal;
  final bool needPendingin;
  final bool needKuli;
  final bool needAsuransi;
  final bool needReturnSuratJalan;
  final bool useInstantFixedPrice;
  final String selectedVendorId;
  final PaymentMethod paymentMethod;

  bool get hasMultiStop => stops.isNotEmpty;

  double get volumeM3 => (lengthCm * widthCm * heightCm) / 1000000.0;

  String get formattedDuration {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    if (h == 0) return '±$m mnt';
    return '±${h}j ${m}m';
  }

  BookingDraft copyWith({
    String? pickup,
    double? pickupLat,
    double? pickupLng,
    List<String>? stops,
    List<(double, double)>? stopCoords,
    String? dropoff,
    double? dropoffLat,
    double? dropoffLng,
    List<(double, double)>? routePath,
    int? distanceKm,
    int? durationMinutes,
    String? selectedVehicleId,
    RoadAccess? roadAccess,
    BookingTimeType? timeType,
    String? scheduleTime,
    String? cargoType,
    int? weightKg,
    int? quantity,
    String? quantityUnit,
    int? lengthCm,
    int? widthCm,
    int? heightCm,
    CargoCondition? cargoCondition,
    String? packing,
    bool? needVentilasi,
    bool? needTerpal,
    bool? needPendingin,
    bool? needKuli,
    bool? needAsuransi,
    bool? needReturnSuratJalan,
    bool? useInstantFixedPrice,
    String? selectedVendorId,
    PaymentMethod? paymentMethod,
  }) {
    return BookingDraft(
      pickup: pickup ?? this.pickup,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      stops: stops ?? this.stops,
      stopCoords: stopCoords ?? this.stopCoords,
      dropoff: dropoff ?? this.dropoff,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      routePath: routePath ?? this.routePath,
      distanceKm: distanceKm ?? this.distanceKm,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      selectedVehicleId: selectedVehicleId ?? this.selectedVehicleId,
      roadAccess: roadAccess ?? this.roadAccess,
      timeType: timeType ?? this.timeType,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      cargoType: cargoType ?? this.cargoType,
      weightKg: weightKg ?? this.weightKg,
      quantity: quantity ?? this.quantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      lengthCm: lengthCm ?? this.lengthCm,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      cargoCondition: cargoCondition ?? this.cargoCondition,
      packing: packing ?? this.packing,
      needVentilasi: needVentilasi ?? this.needVentilasi,
      needTerpal: needTerpal ?? this.needTerpal,
      needPendingin: needPendingin ?? this.needPendingin,
      needKuli: needKuli ?? this.needKuli,
      needAsuransi: needAsuransi ?? this.needAsuransi,
      needReturnSuratJalan: needReturnSuratJalan ?? this.needReturnSuratJalan,
      useInstantFixedPrice: useInstantFixedPrice ?? this.useInstantFixedPrice,
      selectedVendorId: selectedVendorId ?? this.selectedVendorId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.fromCustomer,
    required this.text,
    required this.time,
  });

  final bool fromCustomer;
  final String text;
  final String time;
}

class FleetUnit {
  const FleetUnit({
    required this.id,
    required this.name,
    required this.plateNumber,
    required this.capacityLabel,
    required this.specs,
    required this.verified,
  });

  final String id;
  final String name;
  final String plateNumber;
  final String capacityLabel;
  final List<String> specs;
  final bool verified;
}

class OrderIssue {
  const OrderIssue({
    required this.id,
    required this.orderId,
    required this.reporter,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAtLabel,
    this.resolutionNote = '',
  });

  final String id;
  final String orderId;
  final String reporter;
  final String category;
  final String description;
  final String status; // 'open' | 'resolved'
  final String createdAtLabel;
  final String resolutionNote;

  OrderIssue copyWith({String? status, String? resolutionNote}) {
    return OrderIssue(
      id: id,
      orderId: orderId,
      reporter: reporter,
      category: category,
      description: description,
      status: status ?? this.status,
      createdAtLabel: createdAtLabel,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final bool read;

  AppNotificationItem copyWith({bool? read}) {
    return AppNotificationItem(
      id: id,
      title: title,
      body: body,
      time: time,
      read: read ?? this.read,
    );
  }
}

class AppUserAccount {
  const AppUserAccount({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.region,
    required this.verified,
  });

  final String uid;
  final String name;
  final String email;
  final String role; // 'customer' | 'driver'
  final String region;
  final bool verified;

  AppUserAccount copyWith({bool? verified}) {
    return AppUserAccount(
      uid: uid,
      name: name,
      email: email,
      role: role,
      region: region,
      verified: verified ?? this.verified,
    );
  }
}

class CommodityCatalogItem {
  const CommodityCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.defaultCondition,
    required this.defaultPacking,
    required this.handlingHint,
  });

  final String id;
  final String name;
  final String category; // 'Pertanian' | 'Umum'
  final CargoCondition defaultCondition;
  final String defaultPacking;
  final String handlingHint;
}
