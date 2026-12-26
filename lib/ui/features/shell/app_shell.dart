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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => _showNotificationsSheet(context),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            if (viewModel.unreadNotificationCount > 0)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.harvestGold,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${viewModel.unreadNotificationCount}',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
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
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    viewModel.markAllNotificationsRead();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final items = viewModel.notifications;
        return SafeArea(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pusat Notifikasi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.cardBorder),
                Expanded(
                  child: items.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada notifikasi.',
                            style: TextStyle(color: AppColors.mutedText),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(14),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final n = items[idx];
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.mintCanvas,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: AppColors.cardBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          n.title,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.forestSlate,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        n.time,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.subtleText,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    n.body,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
