import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/data/repositories/logistics_repository.dart';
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
}
