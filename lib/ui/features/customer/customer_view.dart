import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/features/customer/customer_book_tab.dart';
import 'package:sarana_hijau/ui/features/customer/customer_home_tab.dart';
import 'package:sarana_hijau/ui/features/customer/customer_orders_tab.dart';
import 'package:sarana_hijau/ui/features/customer/customer_track_tab.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

class CustomerView extends StatelessWidget {
  const CustomerView({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final tab = viewModel.customerTabIndex;

        if (!isWide) {
          return Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: tab,
                  children: [
                    CustomerHomeTab(viewModel: viewModel, showInlineMap: true),
                    CustomerBookTab(viewModel: viewModel),
                    CustomerTrackTab(viewModel: viewModel, showInlineMap: true),
                    CustomerOrdersTab(viewModel: viewModel),
                  ],
                ),
              ),
              NavigationBar(
                selectedIndex: tab,
                height: 64,
                backgroundColor: AppColors.surfaceWhite,
                indicatorColor: AppColors.softGreen,
                onDestinationSelected: viewModel.setCustomerTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.map_outlined),
                    selectedIcon: Icon(
                      Icons.map_rounded,
                      color: AppColors.primaryLeafGreen,
                    ),
                    label: 'Pesan',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.tune_outlined),
                    selectedIcon: Icon(
                      Icons.tune_rounded,
                      color: AppColors.primaryLeafGreen,
                    ),
                    label: 'Layanan',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.location_on_outlined),
                    selectedIcon: Icon(
                      Icons.location_on_rounded,
                      color: AppColors.primaryLeafGreen,
                    ),
                    label: 'Tracking',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(
                      Icons.receipt_long_rounded,
                      color: AppColors.primaryLeafGreen,
                    ),
                    label: 'Pesanan',
                  ),
                ],
              ),
            ],
          );
        }

        final showSplitMap = tab != 3;
        return Row(
          children: [
            NavigationRail(
              selectedIndex: tab,
              onDestinationSelected: viewModel.setCustomerTab,
              backgroundColor: AppColors.surfaceWhite,
              indicatorColor: AppColors.softGreen,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(
                    Icons.map_rounded,
                    color: AppColors.primaryLeafGreen,
                  ),
                  label: Text('Pesan'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.tune_outlined),
                  selectedIcon: Icon(
                    Icons.tune_rounded,
                    color: AppColors.primaryLeafGreen,
                  ),
                  label: Text('Layanan'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.location_on_outlined),
                  selectedIcon: Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primaryLeafGreen,
                  ),
                  label: Text('Tracking'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primaryLeafGreen,
                  ),
                  label: Text('Pesanan'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, color: AppColors.cardBorder),

            if (showSplitMap) ...[
              SizedBox(
                width: 440,
                child: IndexedStack(
                  index: tab,
                  children: [
                    CustomerHomeTab(viewModel: viewModel, showInlineMap: false),
                    CustomerBookTab(viewModel: viewModel),
                    CustomerTrackTab(
                      viewModel: viewModel,
                      showInlineMap: false,
                    ),
                    const SizedBox.shrink(),
                  ],
                ),
              ),
              const VerticalDivider(width: 1, color: AppColors.cardBorder),
              Expanded(child: _buildFullHeightMap(context, tab)),
            ] else
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: CustomerOrdersTab(viewModel: viewModel),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFullHeightMap(BuildContext context, int tab) {
    final isTracking = tab == 2;
    final b = viewModel.booking;
    final order = viewModel.activeOrder;

    Widget? topBanner;
    if (isTracking) {
      topBanner = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.forestSlate.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${order.id} • ${order.driverName}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () {
              final link =
                  'https://transport-tracker-aea2f.web.app/#/track/${order.id.toLowerCase()}';
              Clipboard.setData(ClipboardData(text: link));
              showAppToast(
                context,
                'Link Live Tracking disalin! Bagikan ke penerima.',
                backgroundColor: AppColors.controlSlateBlue,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.controlSlateBlue,
            ),
            icon: const Icon(Icons.share_rounded, size: 16),
            label: const Text('Bagikan Link Tracking'),
          ),
        ],
      );
    } else if (viewModel.mapPickMode != MapPickMode.none) {
      final isPickup = viewModel.mapPickMode == MapPickMode.pickup;
      topBanner = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.controlSlateBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                isPickup
                    ? 'Ketuk peta untuk menempatkan Pin Lokasi Jemput'
                    : 'Ketuk peta untuk menempatkan Pin Lokasi Tujuan',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            TextButton(
              onPressed: () => viewModel.setMapPickMode(MapPickMode.none),
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    return RouteMapBanner(
      originCoords: (b.pickupLat, b.pickupLng),
      destCoords: (b.dropoffLat, b.dropoffLng),
      stopCoords: b.stopCoords,
      routePath: b.routePath,
      showLiveTruck: isTracking,
      originLabel: isTracking ? 'Kebun Bandungan' : 'Lokasi Jemput',
      destLabel: isTracking ? 'Pasar Induk JKT' : 'Tujuan Akhir',
      bottomLeftText: isTracking
          ? 'Live GPS • ${order.vehicle} • Ventilasi OK'
          : viewModel.isComputingRoute
              ? 'Menghitung rute jalan asli (Google Routes)...'
              : b.hasMultiStop
                  ? 'Rute Multi-stop (${b.stops.length + 2} titik) • ${b.distanceKm} km'
                  : 'Rute Jalan • ${b.distanceKm} km • ${viewModel.selectedVehicle.shortName}',
      bottomRightText: isTracking
          ? 'ETA ${order.eta.split('(').first.trim()}'
          : b.timeType == BookingTimeType.seharian
              ? 'Sewa 10 Jam'
              : b.formattedDuration,
      topOverlay: topBanner,
      onMapTap: isTracking
          ? null
          : (lat, lng) async {
              final msg = await viewModel.handleMapTap(lat, lng);
              if (msg != null && context.mounted) {
                showAppToast(context, msg);
              }
            },
    );
  }
}
