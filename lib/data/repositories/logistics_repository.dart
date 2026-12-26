import 'package:sarana_hijau/domain/models/logistics_models.dart';

/// In-memory repository serving as the single source of truth across
/// Customer, Vendor/Driver, and Admin Control Tower views.
/// Structured so it can later be swapped for REST API or Firestore services.
class LogisticsRepository {
  LogisticsRepository()
      : _orders = _initialOrders(),
        _vendors = _initialVendors(),
        _chatMessages = _initialChats();

  final List<ShipmentOrder> _orders;
  final List<VendorPartner> _vendors;
  final List<ChatMessage> _chatMessages;

  List<ShipmentOrder> get orders => List.unmodifiable(_orders);
  List<VendorPartner> get vendors => List.unmodifiable(_vendors);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);

  void addOrder(ShipmentOrder order) {
    _orders.insert(0, order);
  }

  void updateOrder(String orderId, ShipmentOrder Function(ShipmentOrder) transform) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orders[idx] = transform(_orders[idx]);
  }

  void verifyVendor(String vendorId) {
    final idx = _vendors.indexWhere((v) => v.id == vendorId);
    if (idx == -1) return;
    _vendors[idx] = _vendors[idx].copyWith(verified: true);
  }

  void addChatMessage(ChatMessage message) {
    _chatMessages.add(message);
  }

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
        ),
        const ShipmentOrder(
          id: 'SH-2612-085',
          category: 'Pertanian',
          commodity: 'Bibit Kelapa Genjah & Alpukat (Tinggi 1.8m)',
          customer: 'CV Pembibitan Nusantara',
          pickup: 'Purworejo, Jawa Tengah',
          dropoff: 'Subang & Indramayu (Multi-stop)',
          distanceKm: 320,
          weightKg: 950,
          vehicle: 'Pickup L300 Rak Bibit + Jaring Paranet',
          roadAccess: 'Jalan Desa Sempit',
          tags: ['Tinggi 180cm', 'Multi-stop', 'Ventilasi'],
          status: OrderStatus.pendingHybrid,
          stepIndex: 2,
          vendorName: 'Menunggu Konfirmasi Admin',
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
