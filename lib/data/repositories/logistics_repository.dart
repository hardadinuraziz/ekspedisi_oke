import 'package:sarana_hijau/domain/models/logistics_models.dart';

/// In-memory repository serving as the single source of truth across
/// Customer, Vendor/Driver, and Admin Control Tower views, backed by
/// real-time Cloud Firestore sync in [AppViewModel].
class LogisticsRepository {
  LogisticsRepository()
      : _orders = _initialOrders(),
        _vendors = _initialVendors(),
        _vehicles = _initialVehicles(),
        _commodities = _initialCommodities(),
        _users = _initialUsers(),
        _issues = _initialIssues(),
        _notifications = _initialNotifications(),
        _chatMessages = _initialChats();

  final List<ShipmentOrder> _orders;
  final List<VendorPartner> _vendors;
  final List<VehicleCatalogItem> _vehicles;
  final List<CommodityCatalogItem> _commodities;
  final List<AppUserAccount> _users;
  final List<OrderIssue> _issues;
  final List<AppNotificationItem> _notifications;
  final List<ChatMessage> _chatMessages;

  List<ShipmentOrder> get orders => List.unmodifiable(_orders);
  List<VendorPartner> get vendors => List.unmodifiable(_vendors);
  List<VehicleCatalogItem> get vehicles => List.unmodifiable(_vehicles);
  List<CommodityCatalogItem> get commodities => List.unmodifiable(_commodities);
  List<AppUserAccount> get users => List.unmodifiable(_users);
  List<OrderIssue> get issues => List.unmodifiable(_issues);
  List<AppNotificationItem> get notifications =>
      List.unmodifiable(_notifications);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);

  void addOrder(ShipmentOrder order) {
    _orders.insert(0, order);
  }

  void updateOrder(
    String orderId,
    ShipmentOrder Function(ShipmentOrder) transform,
  ) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orders[idx] = transform(_orders[idx]);
  }

  void addVendor(VendorPartner vendor) {
    _vendors.insert(0, vendor);
  }

  void verifyVendor(String vendorId) {
    final idx = _vendors.indexWhere((v) => v.id == vendorId);
    if (idx == -1) return;
    _vendors[idx] = _vendors[idx].copyWith(verified: true);
  }

  void toggleVendorAvailability(String vendorId) {
    final idx = _vendors.indexWhere((v) => v.id == vendorId);
    if (idx == -1) return;
    _vendors[idx] = _vendors[idx].copyWith(available: !_vendors[idx].available);
  }

  void replaceVendors(List<VendorPartner> list) {
    _vendors
      ..clear()
      ..addAll(list);
  }

  void saveVehicle(VehicleCatalogItem item) {
    final idx = _vehicles.indexWhere((v) => v.id == item.id);
    if (idx == -1) {
      _vehicles.add(item);
    } else {
      _vehicles[idx] = item;
    }
  }

  void addCommodity(CommodityCatalogItem item) {
    _commodities.insert(0, item);
  }

  void verifyUser(String uid) {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx == -1) return;
    _users[idx] = _users[idx].copyWith(verified: true);
  }

  void addIssue(OrderIssue issue) {
    _issues.insert(0, issue);
  }

  void resolveIssue(String issueId, String resolutionNote) {
    final idx = _issues.indexWhere((i) => i.id == issueId);
    if (idx == -1) return;
    _issues[idx] = _issues[idx].copyWith(
      status: 'resolved',
      resolutionNote: resolutionNote,
    );
  }

  void addNotification(AppNotificationItem item) {
    _notifications.insert(0, item);
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(read: true);
    }
  }

  void addChatMessage(ChatMessage message) {
    _chatMessages.add(message);
  }

  void replaceChatMessages(List<ChatMessage> messages) {
    _chatMessages
      ..clear()
      ..addAll(messages);
  }

  static List<VehicleCatalogItem> _initialVehicles() => [
        const VehicleCatalogItem(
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
        const VehicleCatalogItem(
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
        const VehicleCatalogItem(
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
        const VehicleCatalogItem(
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
        const VehicleCatalogItem(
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

  static List<CommodityCatalogItem> _initialCommodities() => [
        const CommodityCatalogItem(
          id: 'c1',
          name: 'Hasil Kebun / Buah & Sayur',
          category: 'Pertanian',
          defaultCondition: CargoCondition.segar,
          defaultPacking: 'Keranjang Plastik',
          handlingHint: 'Butuh ventilasi udara & terpal pelindung',
        ),
        const CommodityCatalogItem(
          id: 'c2',
          name: 'Bibit & Benih Tanaman',
          category: 'Pertanian',
          defaultCondition: CargoCondition.bibitHidup,
          defaultPacking: 'Polibag / Rak Bibit',
          handlingHint: 'Perhatikan tinggi tanaman & jaring paranet',
        ),
        const CommodityCatalogItem(
          id: 'c3',
          name: 'Pupuk & Sarpras Tani',
          category: 'Pertanian',
          defaultCondition: CargoCondition.kering,
          defaultPacking: 'Karung 50kg',
          handlingHint: 'Wajib terpal anti hujan dobel',
        ),
        const CommodityCatalogItem(
          id: 'c4',
          name: 'Barang Dagangan / Grosir',
          category: 'Umum',
          defaultCondition: CargoCondition.kering,
          defaultPacking: 'Kardus / Palet',
          handlingHint: 'Susun rapi & ikat pengaman bak',
        ),
        const CommodityCatalogItem(
          id: 'c5',
          name: 'Material Proyek & Peralatan',
          category: 'Umum',
          defaultCondition: CargoCondition.kering,
          defaultPacking: 'Ikat / Curah Terpal',
          handlingHint: 'Cek batas tonase & akses bongkar lokasi',
        ),
        const CommodityCatalogItem(
          id: 'c6',
          name: 'Elektronik / Pecah Belah',
          category: 'Umum',
          defaultCondition: CargoCondition.fragile,
          defaultPacking: 'Krat Kayu',
          handlingHint: 'Gunakan box tertutup & asuransi muatan',
        ),
      ];

  static List<AppUserAccount> _initialUsers() => [
        const AppUserAccount(
          uid: 'u1',
          name: 'Kelompok Tani Makmur Bandungan',
          email: 'tani.makmur@saranahijau.id',
          role: 'customer',
          region: 'Jawa Tengah',
          verified: true,
        ),
        const AppUserAccount(
          uid: 'u2',
          name: 'CV Pembibitan Nusantara',
          email: 'ops@pembibitannusantara.co.id',
          role: 'customer',
          region: 'Jawa Tengah',
          verified: false,
        ),
        const AppUserAccount(
          uid: 'u3',
          name: 'Slamet Riyadi (Mitra Driver)',
          email: 'slamet.driver@taniexpress.id',
          role: 'driver',
          region: 'Jawa Tengah',
          verified: true,
        ),
        const AppUserAccount(
          uid: 'u4',
          name: 'Dedi Pratama (Calon Mitra Driver)',
          email: 'dedi.armada@gmail.com',
          role: 'driver',
          region: 'Jawa Timur',
          verified: false,
        ),
      ];

  static List<OrderIssue> _initialIssues() => [
        const OrderIssue(
          id: 'ISS-01',
          orderId: 'SH-2612-084',
          reporter: 'Driver • Slamet Riyadi',
          category: 'Akses Jalan / Cuaca',
          description:
              'Hujan deras di akses kebun Bandungan; butuh tambahan terpal dobel & waktu muat +25 menit.',
          status: 'open',
          createdAtLabel: 'Hari ini, 13:55 WIB',
        ),
      ];

  static List<AppNotificationItem> _initialNotifications() => [
        const AppNotificationItem(
          id: 'n1',
          title: 'Penawaran Vendor Masuk • SH-2612-085',
          body:
              '2 mitra armada mengajukan penawaran harga untuk pengiriman Bibit Kelapa Genjah.',
          time: '14:05 WIB',
          read: false,
        ),
        const AppNotificationItem(
          id: 'n2',
          title: 'Pickup Terverifikasi • SH-2612-084',
          body:
              'Driver Slamet Riyadi mengunggah foto muatan & cek ventilasi di Kebun Bandungan.',
          time: '13:50 WIB',
          read: false,
        ),
        const AppNotificationItem(
          id: 'n3',
          title: 'e-POD & Berita Acara Terbit • SH-2612-081',
          body:
              'Pengiriman Pupuk Organik ke Garut telah selesai dan dikonfirmasi penerima.',
          time: '11:22 WIB',
          read: true,
        ),
      ];

  static List<ShipmentOrder> _initialOrders() => [
        const ShipmentOrder(
          id: 'SH-2612-084',
          category: 'Pertanian',
          commodity: 'Alpukat Mentega & Durian Montong',
          customer: 'Kelompok Tani Makmur Bandungan',
          pickup: 'Bandungan, Kab. Semarang',
          dropoff: 'Pasar Induk Kramat Jati, Jakarta',
          distanceKm: 445,
          weightKg: 1400,
          quantity: 35,
          quantityUnit: 'Keranjang',
          lengthCm: 240,
          widthCm: 155,
          heightCm: 150,
          cargoCondition: 'Segar / Mudah Busuk',
          vehicle: 'CDE Bak Berventilasi + Terpal',
          roadAccess: 'Jalan Tanah / Kebun',
          tags: ['Ventilasi', 'Terpal', 'Bongkar Muat'],
          status: OrderStatus.inTransit,
          stepIndex: 4,
          vendorName: 'CV Tani Express Jateng',
          driverName: 'Slamet Riyadi (H 8421 CG)',
          modalPrice: 1850000,
          sellPrice: 2280000,
          extraCost: 110000,
          docs: ShipmentDocs(
            doReady: true,
            suratJalan: true,
            fotoPickup: true,
            epod: false,
            beritaAcara: false,
          ),
          eta: '19:40 WIB (Tol Cipali KM 142)',
          pickupPhotoLabel:
              'Foto keranjang alpukat + ventilasi samping (13:50 WIB)',
        ),
        const ShipmentOrder(
          id: 'SH-2612-085',
          category: 'Pertanian',
          commodity: 'Bibit Kelapa Genjah & Alpukat (Tinggi 1.8m)',
          customer: 'CV Pembibitan Nusantara',
          pickup: 'Purworejo, Jawa Tengah',
          dropoff: 'Subang & Indramayu (Multi-stop)',
          stops: ['Gudang Pengepul Cirebon'],
          distanceKm: 320,
          weightKg: 950,
          quantity: 180,
          quantityUnit: 'Polibag',
          lengthCm: 280,
          widthCm: 165,
          heightCm: 180,
          cargoCondition: 'Bibit / Tanaman Hidup',
          vehicle: 'CDD Long / Rak Bibit',
          roadAccess: 'Jalan Desa Sempit',
          tags: ['Tinggi 180cm', 'Multi-stop', 'Ventilasi'],
          status: OrderStatus.pendingHybrid,
          stepIndex: 2,
          vendorName: 'Menunggu Konfirmasi / Bidding',
          driverName: '-',
          modalPrice: 1250000,
          sellPrice: 1580000,
          extraCost: 85000,
          docs: ShipmentDocs(
            doReady: true,
            suratJalan: false,
            fotoPickup: false,
            epod: false,
            beritaAcara: false,
          ),
          eta: 'Jadwal Besok 05:00 WIB',
          bids: [
            VendorBid(
              id: 'bid-1',
              orderId: 'SH-2612-085',
              vendorId: 'v1',
              vendorName: 'CV Tani Express Jateng',
              vehicle: 'Pickup L300 Rak Bibit + Paranet',
              offerPrice: 1520000,
              etaPickup: '35 mnt',
              note: 'Siap rak bibit 2 tingkat & penyiraman sebelum berangkat.',
              createdAtLabel: '14:02 WIB',
            ),
            VendorBid(
              id: 'bid-2',
              orderId: 'SH-2612-085',
              vendorId: 'v2',
              vendorName: 'Mitra Angkut Merapi',
              vehicle: 'CDE Bak Tinggi + Jaring Paranet',
              offerPrice: 1480000,
              etaPickup: '50 mnt',
              note: 'Driver berpengalaman jalur desa Purworejo–Subang.',
              createdAtLabel: '14:05 WIB',
            ),
          ],
        ),
        const ShipmentOrder(
          id: 'SH-2612-081',
          category: 'Pertanian',
          commodity: 'Pupuk Organik Granul & Mulsa',
          customer: 'Koperasi Tani Sejahtera Garut',
          pickup: 'Cikampek, Karawang',
          dropoff: 'Cisurupan, Garut',
          distanceKm: 165,
          weightKg: 3800,
          quantity: 76,
          quantityUnit: 'Karung',
          lengthCm: 360,
          widthCm: 190,
          heightCm: 150,
          cargoCondition: 'Kering / Karungan',
          vehicle: 'CDD Bak Tertutup Terpal Dobel',
          roadAccess: 'Jalan Desa Sempit',
          tags: ['Terpal Anti Hujan', 'Kuli Muat'],
          status: OrderStatus.completed,
          stepIndex: 5,
          vendorName: 'PT Agro Armada Priangan',
          driverName: 'Asep Kurniawan (D 9102 YU)',
          modalPrice: 1100000,
          sellPrice: 1420000,
          extraCost: 75000,
          docs: ShipmentDocs(
            doReady: true,
            suratJalan: true,
            fotoPickup: true,
            epod: true,
            beritaAcara: true,
          ),
          eta: 'Tiba 11:20 WIB',
          recipientName: 'Bpk. Dadan (Gudang Koperasi Garut)',
          epodNote: '76 karung lengkap, kering, terpal rapat',
          epodSigned: true,
        ),
      ];

  static List<VendorPartner> _initialVendors() => [
        const VendorPartner(
          id: 'v1',
          name: 'CV Tani Express Jateng',
          region: 'Jawa Tengah',
          pool: 'Pool Ungaran, Semarang',
          fleet: 'CDE Berventilasi, Pickup L300',
          rating: 4.9,
          trips: 142,
          specialization: 'Spesialis Buah & Sayur',
          priceFactor: 1.0,
          etaPickup: '35 mnt',
          verified: true,
          coverageArea: 'Jateng – Jabodetabek – Jabar (hingga 550 km)',
          available: true,
        ),
        const VendorPartner(
          id: 'v2',
          name: 'Mitra Angkut Merapi',
          region: 'Jawa Tengah',
          pool: 'Pool Boyolali',
          fleet: 'CDE, CDD Terpal Dobel',
          rating: 4.7,
          trips: 89,
          specialization: 'Akses Jalan Kebun & Lereng',
          priceFactor: 0.94,
          etaPickup: '50 mnt',
          verified: true,
          coverageArea: 'Jateng – DIY – Pantura (hingga 450 km)',
          available: true,
        ),
        const VendorPartner(
          id: 'v3',
          name: 'PT Agro Armada Priangan',
          region: 'Jawa Barat',
          pool: 'Pool Bandung Timur',
          fleet: 'CDD, Fuso, Reefer Dingin',
          rating: 4.8,
          trips: 210,
          specialization: 'Cold Chain & Pupuk',
          priceFactor: 1.08,
          etaPickup: '45 mnt',
          verified: true,
          coverageArea: 'Jabar – Jabodetabek – Banten (hingga 400 km)',
          available: true,
        ),
        const VendorPartner(
          id: 'v4',
          name: 'Koperasi Truk Tani Malang',
          region: 'Jawa Timur',
          pool: 'Pool Batu & Malang',
          fleet: 'Pickup, CDE Rak Bibit',
          rating: 4.6,
          trips: 64,
          specialization: 'Hortikultura & Bibit',
          priceFactor: 0.96,
          etaPickup: '40 mnt',
          verified: false,
          coverageArea: 'Jatim – Bali – Jateng (hingga 600 km)',
          available: true,
        ),
      ];

  static List<ChatMessage> _initialChats() => [
        const ChatMessage(
          fromCustomer: false,
          text:
              'Siang Pak, saya sudah dekat gapura kebun Bandungan. Akses jalan tanah masih aman dilewati CDE.',
          time: '13:42',
        ),
        const ChatMessage(
          fromCustomer: true,
          text:
              'Siap Mas, langsung masuk ke pos timbang sebelah utara ya. Keranjang alpukat sudah siap muat.',
          time: '13:45',
        ),
        const ChatMessage(
          fromCustomer: false,
          text: 'Oke Pak, terpal & ventilasi samping sudah saya siapkan.',
          time: '13:46',
        ),
      ];
}
