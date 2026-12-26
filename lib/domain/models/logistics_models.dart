enum AppRole { customer, vendor, admin, design }

enum CustomerMode { pertanian, umum }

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

  int get netMargin => sellPrice - modalPrice - extraCost;

  double get marginPercent => sellPrice == 0 ? 0 : (netMargin / sellPrice) * 100;

  ShipmentOrder copyWith({
    OrderStatus? status,
    int? stepIndex,
    String? vendorName,
    String? driverName,
    ShipmentDocs? docs,
    String? eta,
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
      vehicle: vehicle,
      roadAccess: roadAccess,
      tags: tags,
      status: status ?? this.status,
      stepIndex: stepIndex ?? this.stepIndex,
      vendorName: vendorName ?? this.vendorName,
      driverName: driverName ?? this.driverName,
      modalPrice: modalPrice,
      sellPrice: sellPrice,
      extraCost: extraCost,
      docs: docs ?? this.docs,
      eta: eta ?? this.eta,
      paymentMethod: paymentMethod,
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

  VendorPartner copyWith({bool? verified}) {
    return VendorPartner(
      id: id,
      name: name,
      region: region,
      pool: pool,
      fleet: fleet,
      rating: rating,
      trips: trips,
      specialization: specialization,
      priceFactor: priceFactor,
      etaPickup: etaPickup,
      verified: verified ?? this.verified,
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
  final int heightCm;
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
    int? heightCm,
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
      heightCm: heightCm ?? this.heightCm,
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
