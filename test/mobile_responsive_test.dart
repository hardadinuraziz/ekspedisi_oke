import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/data/repositories/logistics_repository.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/main.dart';
import 'package:sarana_hijau/ui/features/recipient/recipient_tracking_view.dart';
import 'package:sarana_hijau/ui/features/shell/app_shell.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

void main() {
  testWidgets(
      'All portals and tabs render cleanly without overflow on 360x800 mobile screen',
      (WidgetTester tester) async {
    // Strict compact Android phone viewport (360 x 800)
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final vm = AppViewModel(repository: LogisticsRepository());

    // 1. Customer App — all 4 tabs + checkout step 2 + Terjadwal mode
    await tester.pumpWidget(SaranaHijauApp(viewModel: vm));
    await tester.pump();
    expect(find.text('Sarana Hijau'), findsOneWidget);

    vm.updateBooking((d) => d.copyWith(timeType: BookingTimeType.terjadwal));
    await tester.pump();

    vm.setCustomerTab(1);
    await tester.pump();
    vm.setCheckoutStep(2);
    await tester.pump();

    vm.setCustomerTab(2);
    await tester.pump();

    vm.setCustomerTab(3);
    await tester.pump();
    vm.setOrdersFilterTab(2); // Selesai tab with rating + review input
    await tester.pump();

    // 2. Driver Portal — all 3 tabs
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(viewModel: vm, portalRole: AppRole.vendor),
      ),
    );
    await tester.pump();
    vm.setVendorTab(1);
    await tester.pump();
    vm.setVendorTab(2);
    await tester.pump();

    // 3. Admin Ops Portal — all 4 tabs
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(viewModel: vm, portalRole: AppRole.admin),
      ),
    );
    await tester.pump();
    vm.setAdminTab(1);
    await tester.pump();
    vm.setAdminTab(2);
    await tester.pump();
    vm.setAdminTab(3);
    await tester.pump();

    // 4. Public Recipient e-POD page
    await tester.pumpWidget(
      MaterialApp(
        home: RecipientTrackingView(viewModel: vm, orderId: 'sh-2612-084'),
      ),
    );
    await tester.pump();
  });
}
