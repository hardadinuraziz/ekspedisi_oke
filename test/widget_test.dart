import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/data/repositories/logistics_repository.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/main.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

void main() {
  testWidgets(
      'Production Customer app renders cleanly without role switcher and supports full booking flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final vm = AppViewModel(repository: LogisticsRepository());
    await tester.pumpWidget(SaranaHijauApp(viewModel: vm));
    await tester.pump();

    // 1. Clean customer header without role switcher buttons
    expect(find.text('Sarana Hijau'), findsOneWidget);
    expect(find.text('Portal Driver'), findsNothing);
    expect(find.text('Admin Ops'), findsNothing);
    expect(find.text('Design System'), findsNothing);
    expect(find.text('Lokasi Jemput & Tujuan'), findsOneWidget);

    // 2. Add dynamic Multi-stop
    expect(vm.booking.stops.length, 0);
    await tester.tap(find.text('+ Multi-stop'));
    await tester.pump();
    expect(vm.booking.stops.length, 1);

    // 3. Navigate to Layanan & Add-ons checkout, then Rincian Harga
    await tester.tap(find.text('Lanjut →'));
    await tester.pump();
    expect(find.text('Layanan Tambahan (Add-ons)'), findsOneWidget);

    vm.setCheckoutStep(2);
    await tester.pump();
    expect(find.text('Rincian Harga Transparan'), findsOneWidget);
    expect(find.text('Metode Pembayaran'), findsOneWidget);

    // 4. Submit order and verify it appears on Pesanan tab
    final initialCount = vm.orders.length;
    final newOrderId = vm.submitCustomerOrder();
    await tester.pump();
    expect(vm.orders.length, initialCount + 1);
    expect(find.text('Pemesanan Saya'), findsOneWidget);
    expect(find.text(newOrderId), findsOneWidget);

    // 5. Switch to Live Tracking and verify Share Link button
    vm.setCustomerTab(2);
    await tester.pump();
    expect(find.text('Bagikan Link Tracking'), findsOneWidget);
  });

  test('Slide 4–10 PPT features: recommendation, bidding, hybrid dispatch, margin edit, issues & master data', () {
    final vm = AppViewModel(repository: LogisticsRepository());

    // Slide 6: Mode Umum vs Pertanian adapts defaults
    vm.setCustomerMode(CustomerMode.umum);
    expect(vm.booking.cargoType, 'Barang Dagangan / Grosir');
    expect(vm.booking.packing, 'Kardus / Palet');

    vm.setCustomerMode(CustomerMode.pertanian);
    expect(vm.booking.cargoType, 'Hasil Kebun / Buah & Sayur');

    // Slide 8: Smart recommendation considers weight, volume, height, road access, cooling
    vm.updateBooking(
      (d) => d.copyWith(
        weightKg: 900,
        lengthCm: 200,
        widthCm: 140,
        heightCm: 195,
        cargoCondition: CargoCondition.bibitHidup,
        needPendingin: false,
      ),
    );
    expect(vm.recommendedVehicle.id, 'cdd_long');

    vm.updateBooking(
      (d) => d.copyWith(
        weightKg: 800,
        heightCm: 130,
        cargoCondition: CargoCondition.segar,
        needPendingin: true,
      ),
    );
    expect(vm.recommendedVehicle.supportsCooling, isTrue);

    // Slide 8 & 10: Vendor bidding & acceptance
    vm.submitVendorBid(
      orderId: 'SH-2612-085',
      offerPrice: 1450000,
      vehicle: 'CDE Rak Bibit',
      etaPickup: '30 mnt',
      note: 'Siap muat cepat',
    );
    final biddedOrder = vm.findOrderById('SH-2612-085');
    expect(biddedOrder.bids.first.offerPrice, 1450000);

    vm.acceptVendorBid(
      orderId: 'SH-2612-085',
      bidId: biddedOrder.bids.first.id,
      approvedBy: 'Customer',
    );
    expect(vm.findOrderById('SH-2612-085').status, OrderStatus.inTransit);
    expect(vm.findOrderById('SH-2612-085').sellPrice, 1450000);

    // Slide 8 & 10 (Fase 5): Admin per-order financials edit
    vm.adminUpdateOrderFinancials(
      orderId: 'SH-2612-084',
      modalPrice: 1800000,
      extraCost: 150000,
      sellPrice: 2400000,
    );
    expect(vm.findOrderById('SH-2612-084').netMargin, 450000);

    // Slide 4: User verification & Issue handling
    final unverifiedUser = vm.userAccounts.firstWhere((u) => !u.verified);
    vm.verifyUserAccount(unverifiedUser.uid);
    expect(
      vm.userAccounts.firstWhere((u) => u.uid == unverifiedUser.uid).verified,
      isTrue,
    );

    final openBefore = vm.openIssuesCount;
    vm.reportOrderIssue(
      orderId: 'SH-2612-084',
      reporter: 'Customer',
      category: 'Akses Jalan / Cuaca',
      description: 'Jalan kebun licin hujan',
    );
    expect(vm.openIssuesCount, openBefore + 1);
    vm.resolveOrderIssue(vm.issues.first.id, 'Dialihkan ke jalur alternatif');
    expect(vm.openIssuesCount, openBefore);

    // Slide 10 (Fase 2): Master tariff update reflects in auto pricing
    final pickup = vm.vehicleCatalogList.firstWhere((v) => v.id == 'pickup');
    vm.saveVehicleTariff(pickup.copyWith(baseFare: 400000));
    expect(
      vm.vehicleCatalogList.firstWhere((v) => v.id == 'pickup').baseFare,
      400000,
    );
  });
}
