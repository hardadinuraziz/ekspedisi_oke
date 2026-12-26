import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/utils/formatters.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Full-screen responsive Vendor / Driver Portal featuring:
/// - Bursa Order with Competitive Bidding & Instant Accept (Slide 8 & 10)
/// - Active Delivery Execution with 2-way Chat, Pickup Photo Note, Digital Signature e-POD & Issue Escalation
/// - Fleet Management & Registration
class VendorView extends StatefulWidget {
  const VendorView({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<VendorView> createState() => _VendorViewState();
}

class _VendorViewState extends State<VendorView> {
  final TextEditingController _pickupPhotoCtrl = TextEditingController(
    text: 'Foto keranjang muatan + cek ventilasi & terpal dobel',
  );
  final TextEditingController _recipientNameCtrl = TextEditingController(
    text: 'Bpk. Hendra (Lapak Induk B4)',
  );
  final TextEditingController _conditionNoteCtrl = TextEditingController(
    text: 'Buah segar, 0% rusak, berat timbang sesuai',
  );
  final TextEditingController _driverChatCtrl = TextEditingController();

  bool _driverChatOpen = false;
  bool _driverEpodSigned = false;

  static const _driverSteps = [
    'Menuju Kebun',
    'Foto Pickup & Muat',
    'Dalam Perjalanan',
    'Serah Terima & e-POD',
  ];

  AppViewModel get viewModel => widget.viewModel;

  @override
  void dispose() {
    _pickupPhotoCtrl.dispose();
    _recipientNameCtrl.dispose();
    _conditionNoteCtrl.dispose();
    _driverChatCtrl.dispose();
    super.dispose();
  }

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
                      const SizedBox(height: 4),
                      Text(
                        '${o.quantity} ${o.quantityUnit} • ${o.lengthCm}×${o.widthCm}×${o.heightCm} cm (${o.volumeM3.toStringAsFixed(1)} m³) • ${o.cargoCondition}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.subtleText,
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
                          if (o.bids.isNotEmpty)
                            StatusPill(
                              label: '${o.bids.length} Penawaran Masuk',
                              backgroundColor: AppColors.softBlue,
                              textColor: AppColors.controlSlateBlue,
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
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showSubmitBidDialog(context, o),
                              icon: const Icon(
                                Icons.local_offer_outlined,
                                size: 16,
                              ),
                              label: const Text('Ajukan Bid'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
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
                              child: const Text('Terima Langsung'),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Eksekusi Tugas • ${activeJob.id}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forestSlate,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () =>
                          setState(() => _driverChatOpen = !_driverChatOpen),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.chat_outlined, size: 15),
                      label: Text(_driverChatOpen ? 'Tutup Chat' : 'Chat'),
                    ),
                  ],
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
                  label: 'Muatan',
                  value:
                      '${activeJob.quantity} ${activeJob.quantityUnit} • ${activeJob.weightKg} kg (${activeJob.volumeM3.toStringAsFixed(1)} m³)',
                ),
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

        // 2-Way Chat with Customer (Slide 5)
        if (_driverChatOpen) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.harvestGold, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chat Langsung dengan Customer',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.harvestGoldText,
                  ),
                ),
                const SizedBox(height: 8),
                ...viewModel.chatMessages.map(
                  (m) => Align(
                    alignment: m.fromCustomer
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      constraints: const BoxConstraints(maxWidth: 260),
                      decoration: BoxDecoration(
                        color: m.fromCustomer
                            ? const Color(0xFFF0F5F2)
                            : AppColors.harvestGold,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            m.text,
                            style: TextStyle(
                              fontSize: 12,
                              color: m.fromCustomer
                                  ? AppColors.forestSlate
                                  : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.time,
                            style: TextStyle(
                              fontSize: 10,
                              color: m.fromCustomer
                                  ? AppColors.subtleText
                                  : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _driverChatCtrl,
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          hintText: 'Balas pesan customer...',
                        ),
                        onSubmitted: (_) => _sendDriverChat(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.harvestGold,
                      ),
                      onPressed: _sendDriverChat,
                      child: const Text('Kirim'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
                  'Wajib: Bukti Foto Muatan Pickup & Terpal',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLeafGreen,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _pickupPhotoCtrl,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(
                    labelText: 'Keterangan Foto Pickup & Cek Bak',
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.mintCanvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF8DB59D)),
                  ),
                  child: Text(
                    viewModel.pickupPhotoTaken
                        ? '✓ ${activeJob.pickupPhotoLabel.isNotEmpty ? activeJob.pickupPhotoLabel : _pickupPhotoCtrl.text}'
                        : 'Ketuk tombol di bawah untuk unggah bukti foto muatan di kebun',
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
                  'Formulir e-POD & Tanda Tangan Penerima',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLeafGreen,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _recipientNameCtrl,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(
                    labelText: 'Nama Penerima di Pasar / Gudang',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _conditionNoteCtrl,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(
                    labelText: 'Catatan Kondisi Hasil Tani / Berita Acara',
                  ),
                ),
                const SizedBox(height: 12),
                SignaturePadBox(
                  height: 110,
                  onSignatureChanged: (signed) =>
                      setState(() => _driverEpodSigned = signed),
                ),
              ],
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final msg = viewModel.advanceDriverStep(
                    photoNote: _pickupPhotoCtrl.text,
                    recipientName: _recipientNameCtrl.text,
                    conditionNote: _conditionNoteCtrl.text,
                    hasSignature: _driverEpodSigned,
                  );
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
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () =>
                    _showDriverIssueDialog(context, activeJob.id),
                icon: const Icon(
                  Icons.report_problem_outlined,
                  size: 16,
                  color: AppColors.harvestGoldDark,
                ),
                label: const Text(
                  'Laporkan Kendala Lapangan ke Admin',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.harvestGoldDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _sendDriverChat() {
    final text = _driverChatCtrl.text.trim();
    if (text.isEmpty) return;
    viewModel.sendChatMessage(text, fromCustomer: false);
    _driverChatCtrl.clear();
    showAppToast(
      context,
      'Pesan terkirim ke Customer',
      backgroundColor: AppColors.harvestGoldDark,
    );
  }

  Future<void> _showSubmitBidDialog(
    BuildContext context,
    ShipmentOrder order,
  ) async {
    final priceCtrl =
        TextEditingController(text: (order.sellPrice - 50000).toString());
    final vehicleCtrl = TextEditingController(text: order.vehicle);
    final etaCtrl = TextEditingController(text: '35 mnt');
    final noteCtrl = TextEditingController(
      text: 'Armada siap ventilasi + terpal dobel, berpengalaman akses kebun.',
    );

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Ajukan Penawaran • ${order.id}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tarif Penawaran (Rp)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: vehicleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Armada yang Diajukan',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: etaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Estimasi Tiba Jemput (ETA)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan Keunggulan / Perlengkapan',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.harvestGold,
            ),
            onPressed: () {
              final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
              if (price <= 0) return;
              viewModel.submitVendorBid(
                orderId: order.id,
                offerPrice: price,
                vehicle: vehicleCtrl.text,
                etaPickup: etaCtrl.text,
                note: noteCtrl.text,
              );
              Navigator.of(dialogCtx).pop();
              showAppToast(
                context,
                'Penawaran ${formatRupiah(price)} dikirim ke Customer & Admin!',
                backgroundColor: AppColors.harvestGoldDark,
              );
            },
            child: const Text('Kirim Penawaran'),
          ),
        ],
      ),
    );
    priceCtrl.dispose();
    vehicleCtrl.dispose();
    etaCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _showDriverIssueDialog(
    BuildContext context,
    String orderId,
  ) async {
    final descCtrl = TextEditingController();
    var category = 'Akses Jalan / Cuaca';
    const categories = [
      'Akses Jalan / Cuaca',
      'Kendala Muat di Kebun',
      'Biaya Tambahan Lapangan (Tol/Kuli)',
      'Kerusakan Armada',
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(
            'Lapor Kendala • $orderId',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Detail Kendala Lapangan',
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
                if (descCtrl.text.trim().isEmpty) return;
                viewModel.reportOrderIssue(
                  orderId: orderId,
                  reporter: 'Driver • Slamet Riyadi',
                  category: category,
                  description: descCtrl.text,
                );
                Navigator.of(ctx).pop();
                showAppToast(
                  context,
                  'Kendala lapangan terkirim ke Admin Control Tower!',
                  backgroundColor: AppColors.harvestGoldDark,
                );
              },
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
    descCtrl.dispose();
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
