import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/utils/formatters.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Full-screen responsive Vendor / Driver Portal (no mockup bezel or guide text).
class VendorView extends StatelessWidget {
  const VendorView({super.key, required this.viewModel});

  final AppViewModel viewModel;

  static const _driverSteps = [
    'Menuju Kebun',
    'Foto Pickup & Muat',
    'Dalam Perjalanan',
    'Serah Terima & e-POD',
  ];

  @override
  Widget build(BuildContext context) {
    final tab = viewModel.vendorTabIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final content = IndexedStack(
          index: tab,
          children: [
            _buildJobBoardTab(context),
            _buildActiveTaskTab(context),
            _buildFleetTab(context),
          ],
        );

        if (!isWide) {
          return Column(
            children: [
              Expanded(child: content),
              NavigationBar(
                selectedIndex: tab,
                height: 64,
                backgroundColor: AppColors.surfaceWhite,
                indicatorColor: AppColors.softGold,
                onDestinationSelected: viewModel.setVendorTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.work_outline_rounded),
                    selectedIcon: Icon(
                      Icons.work_rounded,
                      color: AppColors.harvestGoldText,
                    ),
                    label: 'Bursa Order',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bolt_outlined),
                    selectedIcon: Icon(
                      Icons.bolt_rounded,
                      color: AppColors.harvestGoldText,
                    ),
                    label: 'Tugas Aktif',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.local_shipping_outlined),
                    selectedIcon: Icon(
                      Icons.local_shipping_rounded,
                      color: AppColors.harvestGoldText,
                    ),
                    label: 'Armada',
                  ),
                ],
              ),
            ],
          );
        }

        // Desktop full-screen Driver/Vendor portal
        return Row(
          children: [
            NavigationRail(
              selectedIndex: tab,
              onDestinationSelected: viewModel.setVendorTab,
              backgroundColor: AppColors.surfaceWhite,
              indicatorColor: AppColors.softGold,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.work_outline_rounded),
                  selectedIcon: Icon(
                    Icons.work_rounded,
                    color: AppColors.harvestGoldText,
                  ),
                  label: Text('Bursa'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bolt_outlined),
                  selectedIcon: Icon(
                    Icons.bolt_rounded,
                    color: AppColors.harvestGoldText,
                  ),
                  label: Text('Tugas'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.local_shipping_outlined),
                  selectedIcon: Icon(
                    Icons.local_shipping_rounded,
                    color: AppColors.harvestGoldText,
                  ),
                  label: Text('Armada'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, color: AppColors.cardBorder),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: content,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildJobBoardTab(BuildContext context) {
    final openOrders = viewModel.openVendorOrders;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Driver Status Header Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.forestSlate,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CV Tani Express Jateng',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF5CB86),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Slamet Riyadi • CDE H 8421 CG',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: viewModel.toggleDriverOnline,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: viewModel.driverOnline
                            ? AppColors.primaryLeafGreen
                            : Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        viewModel.driverOnline ? '● Online' : '○ Offline',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pendapatan Minggu Ini',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Rp 6.450.000',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rating Muatan Tani',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '★ 4.9 / 5.0',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF5CB86),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Bursa Order Wilayah (${openOrders.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestSlate,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Jawa Tengah',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.harvestGoldText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (openOrders.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada order baru di bursa saat ini.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.mutedText),
              ),
            ),
          )
        else
          ...openOrders.map(
            (o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: AppColors.harvestGold, width: 4),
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
                              o.id,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatRupiah(o.modalPrice),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryLeafGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        o.commodity,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${o.pickup} → ${o.dropoff}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusPill(
                            label: o.roadAccess,
                            backgroundColor: AppColors.softGold,
                            textColor: AppColors.harvestGoldText,
                          ),
                          StatusPill(
                            label: '${o.weightKg} kg',
                            backgroundColor: AppColors.dividerLight,
                            textColor: AppColors.forestSlate,
                          ),
                          ...o.tags.map(
                            (t) => StatusPill(
                              label: t,
                              backgroundColor: AppColors.softGreen,
                              textColor: AppColors.primaryLeafGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.harvestGold,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            viewModel.acceptVendorOrder(o.id);
                            showAppToast(
                              context,
                              'Tugas ${o.id} diterima! Lanjutkan pickup di kebun.',
                              backgroundColor: AppColors.harvestGoldDark,
                            );
                          },
                          child: const Text('Terima Penugasan & Mulai Jemput'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActiveTaskTab(BuildContext context) {
    final activeJob = viewModel.activeOrder;
    final step = viewModel.driverActiveStep;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Eksekusi Tugas • ${activeJob.id}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.forestSlate,
                  ),
                ),
                Text(
                  activeJob.commodity,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.mutedText,
                  ),
                ),
                const Divider(height: 20, color: AppColors.dividerLight),
                _KeyValueRow(label: 'Jemput', value: activeJob.pickup),
                const SizedBox(height: 6),
                _KeyValueRow(label: 'Tujuan', value: activeJob.dropoff),
                const SizedBox(height: 6),
                _KeyValueRow(
                  label: 'Akses Jalan',
                  value: activeJob.roadAccess,
                  valueColor: AppColors.harvestGoldText,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Checklist Pengiriman Lapangan',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(_driverSteps.length, (idx) {
                  final reached = idx <= step;
                  final current = idx == step;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: reached
                                ? AppColors.primaryLeafGreen
                                : const Color(0xFFE6EEE9),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${idx + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: reached
                                  ? Colors.white
                                  : const Color(0xFF7D9186),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _driverSteps[idx],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  current ? FontWeight.w700 : FontWeight.w500,
                              color: current
                                  ? AppColors.primaryLeafGreen
                                  : reached
                                      ? AppColors.forestSlate
                                      : const Color(0xFF8A9D92),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primaryLeafGreen, width: 1.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (step <= 1) ...[
                const Text(
                  'Wajib: Foto Muatan Pickup & Terpal',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLeafGreen,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.mintCanvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF8DB59D)),
                  ),
                  child: Text(
                    viewModel.pickupPhotoTaken
                        ? '✓ Foto keranjang alpukat + ventilasi samping terunggah (14:15 WIB)'
                        : 'Ketuk tombol di bawah untuk ambil foto muatan di kebun',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF4C5E54),
                    ),
                  ),
                ),
              ] else if (step == 2) ...[
                const Text(
                  'Dalam Perjalanan Menuju Tujuan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.controlSlateBlue,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'GPS aktif membagikan posisi real-time ke Customer & Admin Sarana Hijau.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.mutedText),
                ),
              ] else ...[
                const Text(
                  'Formulir e-POD & Konfirmasi Penerima',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLeafGreen,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: 'Bpk. Hendra (Lapak Induk B4)',
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(
                    labelText: 'Nama Penerima di Pasar / Gudang',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: 'Buah segar, 0% rusak, berat timbang sesuai',
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(
                    labelText: 'Catatan Kondisi Hasil Tani',
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.mintCanvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Text(
                    viewModel.epodSigned
                        ? '✓ Tanda Tangan Digital Penerima Tersimpan'
                        : 'Siap Konfirmasi e-POD Digital',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryLeafGreen,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final msg = viewModel.advanceDriverStep();
                  showAppToast(context, msg);
                },
                child: Text(
                  step == 1 && !viewModel.pickupPhotoTaken
                      ? 'Unggah Foto Pickup Kebun'
                      : step < 3
                          ? 'Lanjut ke Tahap Berikutnya →'
                          : 'Terbitkan e-POD & Selesaikan Order',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFleetTab(BuildContext context) {
    final fleets = viewModel.fleetUnits;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Armada Terdaftar (${fleets.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.forestSlate,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddFleetDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Daftarkan Armada'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...fleets.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FleetCard(
              name: f.name,
              meta: 'Plat: ${f.plateNumber} • Kapasitas ${f.capacityLabel}',
              specs: f.specs,
              verified: f.verified,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddFleetDialog(BuildContext context) async {
    final nameCtrl = TextEditingController(text: 'Colt Diesel Double (CDD)');
    final plateCtrl = TextEditingController(text: 'H 9214 XY');
    final capCtrl = TextEditingController(text: '4.5 Ton');
    final selectedSpecs = <String>{'Bak Ventilasi', 'Terpal Dobel'};
    const allSpecs = [
      'Bak Ventilasi',
      'Terpal Dobel',
      'Rak Bibit / Paranet',
      'Pendingin / Reefer',
      'Ban Medan Kebun',
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Daftarkan Armada Baru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.forestSlate,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Jenis / Nama Armada',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: plateCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Plat',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: capCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Kapasitas',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Spesifikasi Perlindungan Muatan:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: allSpecs.map((spec) {
                      final active = selectedSpecs.contains(spec);
                      return FilterChip(
                        label: Text(
                          spec,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        selected: active,
                        selectedColor: AppColors.softGreen,
                        onSelected: (v) => setState(() {
                          if (v) {
                            selectedSpecs.add(spec);
                          } else {
                            selectedSpecs.remove(spec);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (nameCtrl.text.trim().isEmpty ||
                                plateCtrl.text.trim().isEmpty) {
                              return;
                            }
                            viewModel.addFleetUnit(
                              name: nameCtrl.text,
                              plateNumber: plateCtrl.text,
                              capacityLabel: capCtrl.text.isEmpty
                                  ? '2.0 Ton'
                                  : capCtrl.text,
                              specs: selectedSpecs.toList(),
                            );
                            Navigator.of(dialogCtx).pop();
                            showAppToast(
                              context,
                              'Armada ${plateCtrl.text.toUpperCase()} didaftarkan (menunggu verifikasi Admin)!',
                            );
                          },
                          child: const Text('Simpan Armada'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.forestSlate,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppColors.mutedText),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _FleetCard extends StatelessWidget {
  const _FleetCard({
    required this.name,
    required this.meta,
    required this.specs,
    this.verified = true,
  });

  final String name;
  final String meta;
  final List<String> specs;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: verified ? 'Terverifikasi' : 'Menunggu Verifikasi',
                  backgroundColor:
                      verified ? AppColors.softGreen : AppColors.softGold,
                  textColor: verified
                      ? AppColors.primaryLeafGreen
                      : AppColors.harvestGoldText,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              meta,
              style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: specs
                  .map(
                    (s) => StatusPill(
                      label: s,
                      backgroundColor: AppColors.dividerLight,
                      textColor: AppColors.forestSlate,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
