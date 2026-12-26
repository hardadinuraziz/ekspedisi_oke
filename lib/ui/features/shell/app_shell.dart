import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/features/admin/admin_view.dart';
import 'package:sarana_hijau/ui/features/auth/auth_dialog.dart';
import 'package:sarana_hijau/ui/features/customer/customer_view.dart';
import 'package:sarana_hijau/ui/features/vendor/vendor_view.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Dedicated production portal shell selected by URL route:
/// - `/`        -> Customer App
/// - `/#/driver` -> Mitra Driver Portal
/// - `/#/admin`  -> Admin Control Tower
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.viewModel,
    this.portalRole = AppRole.customer,
  });

  final AppViewModel viewModel;
  final AppRole portalRole;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.mintCanvas,
          body: Column(
            children: [
              _AppTopBar(viewModel: viewModel, portalRole: portalRole),
              Expanded(
                child: switch (portalRole) {
                  AppRole.customer => CustomerView(viewModel: viewModel),
                  AppRole.vendor => VendorView(viewModel: viewModel),
                  AppRole.admin => AdminView(viewModel: viewModel),
                  AppRole.design => CustomerView(viewModel: viewModel),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AppTopBar extends StatelessWidget {
  const _AppTopBar({
    required this.viewModel,
    required this.portalRole,
  });

  final AppViewModel viewModel;
  final AppRole portalRole;

  @override
  Widget build(BuildContext context) {
    final badgeText = switch (portalRole) {
      AppRole.vendor => 'Portal Mitra Driver',
      AppRole.admin => 'Admin Control Tower',
      _ => 'Logistik Pertanian & Umum',
    };

    return Container(
      color: AppColors.forestSlate,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 560;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLeafGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.local_shipping_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Sarana Hijau',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (!isCompact) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeText,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentMintText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => showAuthDialog(context, viewModel),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: viewModel.isSignedIn
                                ? AppColors.primaryLeafGreen
                                : AppColors.harvestGold,
                            child: Text(
                              viewModel.accountInitials,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (!isCompact) ...[
                            const SizedBox(width: 6),
                            Text(
                              viewModel.isSignedIn
                                  ? viewModel.accountDisplayName
                                  : 'Masuk / Daftar',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
