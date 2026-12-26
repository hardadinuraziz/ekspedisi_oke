import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/utils/formatters.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

class AdminView extends StatelessWidget {
  const AdminView({super.key, required this.viewModel});

  final AppViewModel viewModel;

  static const _regions = ['Semua', 'Jawa Tengah', 'Jawa Barat', 'Jawa Timur'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header & Sub-Tab Switcher
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ADMIN OPERASIONAL • SARANA HIJAU',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AppColors.controlSlateBlue,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Operasional Pengiriman, Kontrol Hybrid & Monitoring Margin',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        _AdminSubTab(
                          label: 'Order & Hybrid Dispatch',
                          selected: viewModel.adminTabIndex == 0,
                          onTap: () => viewModel.setAdminTab(0),
                        ),
                        _AdminSubTab(
                          label: 'Biaya & Margin',
                          selected: viewModel.adminTabIndex == 1,
                          onTap: () => viewModel.setAdminTab(1),
                        ),
                        _AdminSubTab(
                          label: 'Vendor & Pengguna',
                          selected: viewModel.adminTabIndex == 2,
                          onTap: () => viewModel.setAdminTab(2),
                        ),
                        _AdminSubTab(
                          label: viewModel.openIssuesCount > 0
                              ? 'Kendala (${viewModel.openIssuesCount}) & Master'
                              : 'Kendala & Master Data',
                          selected: viewModel.adminTabIndex == 3,
                          onTap: () => viewModel.setAdminTab(3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // KPI Cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 800 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: constraints.maxWidth >= 800 ? 2.1 : 1.32,
                    children: [
                      _KpiCard(
                        label: 'Total Order Aktif',
                        value: '${viewModel.orders.length}',
                        caption: 'Pertanian & Umum',
                        captionColor: AppColors.primaryLeafGreen,
                      ),
                      _KpiCard(
                        label: 'Perlu Kontrol Hybrid',
                        value: '${viewModel.pendingHybridCount}',
                        valueColor: AppColors.harvestGoldDark,
                        caption:
                            '${viewModel.openIssuesCount} kendala terbuka',
                      ),
                      _KpiCard(
                        label: 'Total Nilai Transaksi',
                        value: formatRupiah(viewModel.totalGmv),
                        caption: 'Harga jual customer',
                        captionColor: AppColors.controlSlateBlue,
                      ),
                      _KpiCard(
                        label: 'Estimasi Margin Bersih',
                        value: formatRupiah(viewModel.totalMargin),
                        valueColor: AppColors.primaryLeafGreen,
                        caption:
                            'Rata-rata ${viewModel.averageMarginPct.toStringAsFixed(1)}%',
                        captionColor: AppColors.primaryLeafGreen,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Main Admin Tab Content
              if (viewModel.adminTabIndex == 0) _buildDispatchSection(context),
              if (viewModel.adminTabIndex == 1) _buildMarginSection(context),
              if (viewModel.adminTabIndex == 2)
                _buildVendorsAndUsersSection(context),
              if (viewModel.adminTabIndex == 3)
                _buildIssuesAndMasterDataSection(context),
            ],
          ),
        ),
      ),
    );
  }

  // ================= TAB 0: ORDER & HYBRID DISPATCH =================
  Widget _buildDispatchSection(BuildContext context) {
    final orders = viewModel.filteredAdminOrders;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                const Text(
                  'Monitoring Order & Kelengkapan Dokumen',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _FilterPill(
                      label: 'Semua',
                      selected: viewModel.adminOrderFilter == null,
                      activeColor: AppColors.controlSlateBlue,
                      onTap: () => viewModel.setAdminOrderFilter(null),
                    ),
                    _FilterPill(
                      label: 'Perlu Intervensi Hybrid',
                      selected: viewModel.adminOrderFilter ==
                          OrderStatus.pendingHybrid,
                      activeColor: AppColors.controlSlateBlue,
                      onTap: () => viewModel
                          .setAdminOrderFilter(OrderStatus.pendingHybrid),
                    ),
                    _FilterPill(
                      label: 'Dalam Perjalanan',
                      selected:
                          viewModel.adminOrderFilter == OrderStatus.inTransit,
                      activeColor: AppColors.controlSlateBlue,
                      onTap: () =>
                          viewModel.setAdminOrderFilter(OrderStatus.inTransit),
                    ),
                    _FilterPill(
                      label: 'Selesai (e-POD)',
                      selected:
                          viewModel.adminOrderFilter == OrderStatus.completed,
                      activeColor: AppColors.controlSlateBlue,
                      onTap: () =>
                          viewModel.setAdminOrderFilter(OrderStatus.completed),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: AppColors.cardBorder),
            itemBuilder: (context, index) {
              final o = orders[index];
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${o.id} • ${o.category}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                o.commodity,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedText,
                                ),
                              ),
                              Text(
                                '${o.quantity} ${o.quantityUnit} • ${o.weightKg} kg • ${o.volumeM3.toStringAsFixed(1)} m³',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.subtleText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: o.tags
                                    .map(
                                      (t) => StatusPill(
                                        label: t,
                                        backgroundColor: AppColors.softGreen,
                                        textColor: AppColors.primaryLeafGreen,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.pickup,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '→ ${o.dropoff}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                o.roadAccess,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.harvestGoldDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 200,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.vehicle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                o.vendorName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Slide 8: All 5 delivery documents including Berita Acara (BA)
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            _MiniDocBadge(label: 'DO', ready: o.docs.doReady),
                            _MiniDocBadge(
                              label: 'SJ',
                              ready: o.docs.suratJalan,
                            ),
                            _MiniDocBadge(
                              label: 'Pickup',
                              ready: o.docs.fotoPickup,
                            ),
                            _MiniDocBadge(label: 'e-POD', ready: o.docs.epod),
                            _MiniDocBadge(
                              label: 'BA',
                              ready: o.docs.beritaAcara,
                            ),
                          ],
                        ),
                        if (o.status == OrderStatus.pendingHybrid)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.controlSlateBlue,
                            ),
                            onPressed: () =>
                                _showHybridAssignDialog(context, o),
                            child: const Text('Assign / Override'),
                          )
                        else
                          StatusPill(
                            label: o.status == OrderStatus.completed
                                ? 'Selesai'
                                : 'Terpantau',
                            backgroundColor: o.status == OrderStatus.completed
                                ? AppColors.softGreen
                                : AppColors.softBlue,
                            textColor: o.status == OrderStatus.completed
                                ? AppColors.primaryLeafGreen
                                : AppColors.controlSlateBlue,
                          ),
                      ],
                    ),
                    // Show incoming vendor bids so Admin can approve under Hybrid control
                    if (o.status == OrderStatus.pendingHybrid &&
                        o.bids.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.mintCanvas,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Penawaran Vendor Masuk (${o.bids.length}) — Kontrol Hybrid',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.controlSlateBlue,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...o.bids.map(
                              (bid) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 10,
                                  runSpacing: 6,
                                  children: [
                                    Text(
                                      '${bid.vendorName} • ${bid.vehicle} • ${formatRupiah(bid.offerPrice)} (ETA ${bid.etaPickup})',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.forestSlate,
                                      ),
                                    ),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 32),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                      ),
                                      onPressed: () {
                                        viewModel.acceptVendorBid(
                                          orderId: o.id,
                                          bidId: bid.id,
                                          approvedBy: 'Admin Hybrid',
                                        );
                                        showAppToast(
                                          context,
                                          'Admin menyetujui bid ${bid.vendorName} untuk ${o.id}',
                                          backgroundColor:
                                              AppColors.controlSlateBlue,
                                        );
                                      },
                                      child: const Text('Setujui Bid'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showHybridAssignDialog(
    BuildContext context,
    ShipmentOrder order,
  ) async {
    var selectedVendorId = viewModel.vendors.first.id;
    final driverCtrl = TextEditingController(text: 'Budi Santoso (AD 8812 KM)');
    final vehicleCtrl = TextEditingController(text: order.vehicle);
    final noteCtrl = TextEditingController(
      text: 'Prioritas akses kebun & pengawalan khusus',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(
            'Kontrol Hybrid • ${order.id}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedVendorId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Vendor Mitra',
                  ),
                  items: viewModel.vendors
                      .map(
                        (v) => DropdownMenuItem(
                          value: v.id,
                          child: Text(
                            '${v.name} (${v.region})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedVendorId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: driverCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Driver & Plat Nomor',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: vehicleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Override Armada (Opsional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Pengecualian Hybrid',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.controlSlateBlue,
              ),
              onPressed: () {
                viewModel.adminAssignVendor(
                  order.id,
                  vendorId: selectedVendorId,
                  driverName: driverCtrl.text,
                  vehicleOverride: vehicleCtrl.text,
                  exceptionNote: noteCtrl.text,
                );
                Navigator.of(ctx).pop();
                showAppToast(
                  context,
                  'Kontrol Hybrid: Vendor berhasil ditugaskan untuk ${order.id}!',
                  backgroundColor: AppColors.controlSlateBlue,
                );
              },
              child: const Text('Tugaskan Vendor'),
            ),
          ],
        ),
      ),
    );
    driverCtrl.dispose();
    vehicleCtrl.dispose();
    noteCtrl.dispose();
  }

  // ================= TAB 1: BIAYA & MARGIN =================
  Widget _buildMarginSection(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 860;
        final tableCard = _buildMarginTableCard(context);
        final simulatorCard = _buildMarginSimulatorCard();

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tableCard,
              const SizedBox(height: 16),
              simulatorCard,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 8, child: tableCard),
            const SizedBox(width: 16),
            Expanded(flex: 4, child: simulatorCard),
          ],
        );
      },
    );
  }

  Widget _buildMarginTableCard(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Monitoring & Edit Biaya Margin per Pengiriman',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.forestSlate,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              horizontalMargin: 14,
              headingRowColor: WidgetStateProperty.all(AppColors.mintCanvas),
              columns: const [
                DataColumn(label: Text('Order')),
                DataColumn(label: Text('Modal'), numeric: true),
                DataColumn(label: Text('Tambahan'), numeric: true),
                DataColumn(label: Text('Jual'), numeric: true),
                DataColumn(label: Text('Margin'), numeric: true),
                DataColumn(label: Text('Aksi')),
              ],
              rows: viewModel.orders
                  .map(
                    (o) => DataRow(
                      cells: [
                        DataCell(
                          SizedBox(
                            width: 155,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  o.id,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  o.commodity,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.mutedText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            formatRupiah(o.modalPrice),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        DataCell(
                          Text(
                            formatRupiah(o.extraCost),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.harvestGoldDark,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            formatRupiah(o.sellPrice),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                formatRupiah(o.netMargin),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryLeafGreen,
                                ),
                              ),
                              Text(
                                '${o.marginPercent.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.primaryLeafGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 32),
                            ),
                            onPressed: () =>
                                _showEditOrderFinancialsDialog(context, o),
                            child: const Text('Edit'),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditOrderFinancialsDialog(
    BuildContext context,
    ShipmentOrder order,
  ) async {
    final modalCtrl = TextEditingController(text: order.modalPrice.toString());
    final extraCtrl = TextEditingController(text: order.extraCost.toString());
    final sellCtrl = TextEditingController(text: order.sellPrice.toString());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Edit Biaya & Margin • ${order.id}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: modalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga Modal Vendor (Rp)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: extraCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Biaya Tambahan (Tol/Kuli/Terpal)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sellCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga Jual Customer (Rp)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final m = int.tryParse(modalCtrl.text.trim()) ?? order.modalPrice;
              final e = int.tryParse(extraCtrl.text.trim()) ?? order.extraCost;
              final s = int.tryParse(sellCtrl.text.trim()) ?? order.sellPrice;
              viewModel.adminUpdateOrderFinancials(
                orderId: order.id,
                modalPrice: m,
                extraCost: e,
                sellPrice: s,
              );
              Navigator.of(ctx).pop();
              showAppToast(context, 'Biaya & margin ${order.id} diperbarui!');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    modalCtrl.dispose();
    extraCtrl.dispose();
    sellCtrl.dispose();
  }

  Widget _buildMarginSimulatorCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Simulasi Tarif & Margin',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.forestSlate,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Harga Modal Vendor (Rp)',
              style: TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: viewModel.simModal.toString(),
              keyboardType: TextInputType.number,
              onChanged: (v) => viewModel.updateMarginSimulation(
                modal: int.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Biaya Tambahan (Tol / Kuli / Terpal)',
              style: TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: viewModel.simExtra.toString(),
              keyboardType: TextInputType.number,
              onChanged: (v) => viewModel.updateMarginSimulation(
                extra: int.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Harga Jual ke Customer (Rp)',
              style: TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
            const SizedBox(height: 4),
            TextFormField(
              initialValue: viewModel.simJual.toString(),
              keyboardType: TextInputType.number,
              onChanged: (v) => viewModel.updateMarginSimulation(
                jual: int.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Proyeksi Keuntungan Bersih',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryLeafGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatRupiah(viewModel.simProfit)} (${viewModel.simMarginPct.toStringAsFixed(1)}%)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.forestSlate,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= TAB 2: DATABASE VENDOR & VERIFIKASI PENGGUNA =================
  Widget _buildVendorsAndUsersSection(BuildContext context) {
    final vendors = viewModel.filteredVendors;
    final users = viewModel.userAccounts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    const Text(
                      'Database Vendor per Wilayah, Pool & Jangkauan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forestSlate,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddVendorDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text('Tambah Vendor'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _regions
                      .map(
                        (r) => _FilterPill(
                          label: r == 'Semua' ? 'Semua Wilayah' : r,
                          selected: viewModel.vendorRegionFilter == r,
                          activeColor: AppColors.primaryLeafGreen,
                          onTap: () => viewModel.setVendorRegionFilter(r),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isTwoCol = constraints.maxWidth >= 680;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: vendors.map((v) {
                        return SizedBox(
                          width: isTwoCol
                              ? (constraints.maxWidth - 12) / 2
                              : constraints.maxWidth,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.mintCanvas,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            v.name,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${v.region} • ${v.pool}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusPill(
                                      label: v.verified
                                          ? 'Terverifikasi'
                                          : 'Menunggu Verifikasi',
                                      backgroundColor: v.verified
                                          ? AppColors.softGreen
                                          : AppColors.softGold,
                                      textColor: v.verified
                                          ? AppColors.primaryLeafGreen
                                          : AppColors.harvestGoldText,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Armada: ${v.fleet}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Jangkauan: ${v.coverageArea}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.controlSlateBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Spesialisasi: ${v.specialization} • ★ ${v.rating} (${v.trips} trip)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 34),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                      ),
                                      onPressed: () {
                                        viewModel
                                            .toggleVendorAvailability(v.id);
                                      },
                                      child: Text(
                                        v.available
                                            ? '● Tersedia'
                                            : '○ Penuh',
                                      ),
                                    ),
                                    if (!v.verified)
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(0, 34),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                        ),
                                        onPressed: () {
                                          viewModel.verifyVendor(v.id);
                                          showAppToast(
                                            context,
                                            'Vendor ${v.name} berhasil diverifikasi!',
                                          );
                                        },
                                        child: const Text('Verifikasi Mitra'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Slide 4: Verifikasi Pengguna (Customer & Driver)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verifikasi Pengguna (Customer & Mitra Driver)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 12),
                ...users.map(
                  (u) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.mintCanvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${u.email} • ${u.role.toUpperCase()} • ${u.region}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                        if (u.verified)
                          const StatusPill(
                            label: 'Terverifikasi',
                            backgroundColor: AppColors.softGreen,
                            textColor: AppColors.primaryLeafGreen,
                          )
                        else
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            onPressed: () {
                              viewModel.verifyUserAccount(u.uid);
                              showAppToast(
                                context,
                                'Akun ${u.name} telah diverifikasi!',
                              );
                            },
                            child: const Text('Verifikasi Akun'),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddVendorDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final poolCtrl = TextEditingController();
    final coverageCtrl = TextEditingController(
      text: 'Lintas Provinsi (hingga 450 km)',
    );
    final fleetCtrl = TextEditingController(text: 'CDE Berventilasi, CDD');
    final specCtrl = TextEditingController(text: 'Hasil Kebun & Bibit');
    var region = 'Jawa Tengah';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text(
            'Tambah Vendor Wilayah Baru',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Vendor'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: region,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Wilayah'),
                  items: const ['Jawa Tengah', 'Jawa Barat', 'Jawa Timur']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => region = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: poolCtrl,
                  decoration: const InputDecoration(labelText: 'Lokasi Pool'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: coverageCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Jangkauan Rute'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: fleetCtrl,
                  decoration: const InputDecoration(labelText: 'Jenis Armada'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: specCtrl,
                  decoration: const InputDecoration(labelText: 'Spesialisasi'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                viewModel.addVendor(
                  VendorPartner(
                    id: 'v${viewModel.vendors.length + 1}',
                    name: nameCtrl.text.trim(),
                    region: region,
                    pool: poolCtrl.text.trim().isEmpty
                        ? 'Pool $region'
                        : poolCtrl.text.trim(),
                    fleet: fleetCtrl.text.trim(),
                    rating: 4.8,
                    trips: 1,
                    specialization: specCtrl.text.trim(),
                    priceFactor: 1.0,
                    etaPickup: '45 mnt',
                    verified: true,
                    coverageArea: coverageCtrl.text.trim(),
                    available: true,
                  ),
                );
                Navigator.of(ctx).pop();
                showAppToast(
                  context,
                  'Vendor ${nameCtrl.text.trim()} ditambahkan!',
                );
              },
              child: const Text('Simpan Vendor'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    poolCtrl.dispose();
    coverageCtrl.dispose();
    fleetCtrl.dispose();
    specCtrl.dispose();
  }

  // ================= TAB 3: KENDALA & MASTER DATA (Slide 4 & Slide 10 Fase 2) =================
  Widget _buildIssuesAndMasterDataSection(BuildContext context) {
    final issues = viewModel.issues;
    final vehicles = viewModel.vehicleCatalogList;
    final commodities = viewModel.commodities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Operational Issues / Disputes (Slide 4: Menangani kendala)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Penanganan Kendala Operasional',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 10),
                if (issues.isEmpty)
                  const Text(
                    'Tidak ada kendala operasional saat ini.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.mutedText),
                  )
                else
                  ...issues.map(
                    (iss) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.mintCanvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: iss.status == 'open'
                              ? AppColors.harvestGold
                              : AppColors.cardBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${iss.id} • ${iss.orderId} • ${iss.category}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusPill(
                                label: iss.status == 'open'
                                    ? 'Terbuka'
                                    : 'Selesai',
                                backgroundColor: iss.status == 'open'
                                    ? AppColors.softGold
                                    : AppColors.softGreen,
                                textColor: iss.status == 'open'
                                    ? AppColors.harvestGoldText
                                    : AppColors.primaryLeafGreen,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pelapor: ${iss.reporter} (${iss.createdAtLabel})',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.subtleText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            iss.description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.forestSlate,
                            ),
                          ),
                          if (iss.resolutionNote.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Tindakan Admin: ${iss.resolutionNote}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryLeafGreen,
                              ),
                            ),
                          ],
                          if (iss.status == 'open') ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.controlSlateBlue,
                                  minimumSize: const Size(0, 34),
                                ),
                                onPressed: () =>
                                    _showResolveIssueDialog(context, iss),
                                child: const Text('Selesaikan Kendala'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2. Master Tarif & Armada (Slide 4 & Slide 10 Fase 2)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Master Data Armada & Matriks Tarif',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 10),
                ...vehicles.map(
                  (v) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.mintCanvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${v.name} (Maks ${v.maxWeightKg} kg • ${v.maxVolumeM3} m³)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Dasar ${formatRupiah(v.baseFare)} • ${formatRupiah(v.perKmRate)}/km • Seharian ${formatRupiah(v.fullDayFare)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                          ),
                          onPressed: () =>
                              _showEditVehicleTariffDialog(context, v),
                          child: const Text('Edit Tarif'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 3. Master Jenis Barang (Slide 10 Fase 2)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    const Text(
                      'Master Katalog Jenis Barang (Pertanian & Umum)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forestSlate,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddCommodityDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text('Tambah Jenis Barang'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: commodities
                      .map(
                        (c) => Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.mintCanvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    c.name,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  StatusPill(
                                    label: c.category,
                                    backgroundColor: c.category == 'Pertanian'
                                        ? AppColors.softGreen
                                        : AppColors.softBlue,
                                    textColor: c.category == 'Pertanian'
                                        ? AppColors.primaryLeafGreen
                                        : AppColors.controlSlateBlue,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${c.defaultCondition.label} • ${c.defaultPacking}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showResolveIssueDialog(
    BuildContext context,
    OrderIssue issue,
  ) async {
    final noteCtrl = TextEditingController(
      text: 'Koordinasi terpal ekstra & penyesuaian ETA selesai.',
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Selesaikan Kendala • ${issue.id}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Catatan Penanganan / Solusi Admin',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              viewModel.resolveOrderIssue(issue.id, noteCtrl.text);
              Navigator.of(ctx).pop();
              showAppToast(context, 'Kendala ${issue.id} ditandai selesai!');
            },
            child: const Text('Simpan & Tutup'),
          ),
        ],
      ),
    );
    noteCtrl.dispose();
  }

  Future<void> _showEditVehicleTariffDialog(
    BuildContext context,
    VehicleCatalogItem vehicle,
  ) async {
    final baseCtrl = TextEditingController(text: vehicle.baseFare.toString());
    final kmCtrl = TextEditingController(text: vehicle.perKmRate.toString());
    final dayCtrl = TextEditingController(text: vehicle.fullDayFare.toString());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Edit Tarif • ${vehicle.shortName}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: baseCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tarif Dasar (Rp)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: kmCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Tarif per Km (Rp)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dayCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tarif Sewa Seharian (Rp)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              viewModel.saveVehicleTariff(
                vehicle.copyWith(
                  baseFare:
                      int.tryParse(baseCtrl.text.trim()) ?? vehicle.baseFare,
                  perKmRate:
                      int.tryParse(kmCtrl.text.trim()) ?? vehicle.perKmRate,
                  fullDayFare:
                      int.tryParse(dayCtrl.text.trim()) ?? vehicle.fullDayFare,
                ),
              );
              Navigator.of(ctx).pop();
              showAppToast(
                context,
                'Tarif ${vehicle.shortName} berhasil diperbarui!',
              );
            },
            child: const Text('Simpan Tarif'),
          ),
        ],
      ),
    );
    baseCtrl.dispose();
    kmCtrl.dispose();
    dayCtrl.dispose();
  }

  Future<void> _showAddCommodityDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final packCtrl = TextEditingController(text: 'Keranjang Plastik');
    var category = 'Pertanian';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text(
            'Tambah Jenis Barang',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Komoditas / Jenis Barang',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const ['Pertanian', 'Umum']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: packCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Default Packing',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                viewModel.addCommodity(
                  CommodityCatalogItem(
                    id: 'c${viewModel.commodities.length + 1}',
                    name: nameCtrl.text.trim(),
                    category: category,
                    defaultCondition: category == 'Pertanian'
                        ? CargoCondition.segar
                        : CargoCondition.kering,
                    defaultPacking: packCtrl.text.trim(),
                    handlingHint: 'Sesuai standar Sarana Hijau',
                  ),
                );
                Navigator.of(ctx).pop();
                showAppToast(
                  context,
                  'Jenis barang ${nameCtrl.text.trim()} ditambahkan!',
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    packCtrl.dispose();
  }
}

class _AdminSubTab extends StatelessWidget {
  const _AdminSubTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.controlSlateBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.caption,
    this.valueColor = AppColors.forestSlate,
    this.captionColor = AppColors.mutedText,
  });

  final String label;
  final String value;
  final String caption;
  final Color valueColor;
  final Color captionColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedText,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: captionColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.mintCanvas,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? activeColor : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}

class _MiniDocBadge extends StatelessWidget {
  const _MiniDocBadge({required this.label, required this.ready});

  final String label;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: ready ? AppColors.softGreen : const Color(0xFFF3F6F4),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '${ready ? '✓ ' : ''}$label',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: ready ? AppColors.primaryLeafGreen : AppColors.subtleText,
        ),
      ),
    );
  }
}
