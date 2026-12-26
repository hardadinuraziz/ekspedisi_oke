import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Deliveree-style Live Tracking panel (inline map on mobile, paired with
/// full-height split map on desktop).
class CustomerTrackTab extends StatefulWidget {
  const CustomerTrackTab({
    super.key,
    required this.viewModel,
    this.showInlineMap = true,
  });

  final AppViewModel viewModel;
  final bool showInlineMap;

  @override
  State<CustomerTrackTab> createState() => _CustomerTrackTabState();
}

class _CustomerTrackTabState extends State<CustomerTrackTab> {
  final TextEditingController _chatController = TextEditingController();

  static const _steps = [
    'Order Dibuat',
    'Armada Dialokasikan',
    'Driver Menuju Kebun',
    'Pickup & Foto Muatan',
    'Dalam Perjalanan',
    'Tiba & e-POD Selesai',
  ];

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    widget.viewModel.sendChatMessage(text);
    _chatController.clear();
    showAppToast(context, 'Pesan terkirim ke Driver');
  }

  Future<void> _showReportIssueDialog(
    BuildContext context,
    String orderId,
  ) async {
    final descCtrl = TextEditingController();
    var category = 'Keterlambatan / Rute';
    const categories = [
      'Keterlambatan / Rute',
      'Kondisi Muatan / Ventilasi',
      'Akses Jalan / Cuaca',
      'Ketidaksesuaian Armada / Tarif',
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: Text(
                'Laporkan Kendala • $orderId',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Kendala',
                      ),
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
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
                        labelText: 'Jelaskan kendala di lapangan',
                        hintText: 'Contoh: Truk tertahan banjir di jalan desa...',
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
                    widget.viewModel.reportOrderIssue(
                      orderId: orderId,
                      reporter: 'Customer • ${widget.viewModel.accountDisplayName}',
                      category: category,
                      description: descCtrl.text,
                    );
                    Navigator.of(ctx).pop();
                    showAppToast(
                      context,
                      'Kendala dilaporkan ke Admin Control Tower!',
                      backgroundColor: AppColors.harvestGoldDark,
                    );
                  },
                  child: const Text('Kirim Laporan'),
                ),
              ],
            );
          },
        );
      },
    );
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final order = vm.activeOrder;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (widget.showInlineMap)
          RouteMapBanner(
            height: 235,
            originCoords: (vm.booking.pickupLat, vm.booking.pickupLng),
            destCoords: (vm.booking.dropoffLat, vm.booking.dropoffLng),
            stopCoords: vm.booking.stopCoords,
            routePath: vm.booking.routePath,
            showLiveTruck: true,
            originLabel: 'Kebun Bandungan',
            destLabel: 'Pasar Induk JKT',
            bottomLeftText: 'Ventilasi OK • Terpal Terpasang',
            bottomRightText: '${order.weightKg} kg',
            topOverlay: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.forestSlate.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${order.id} • ETA ${order.eta.split('(').first.trim()}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  elevation: 1,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      final link =
                          'https://transport-tracker-aea2f.web.app/#/track/${order.id.toLowerCase()}';
                      Clipboard.setData(ClipboardData(text: link));
                      showAppToast(
                        context,
                        'Link Live Tracking disalin! Bagikan ke penerima.',
                        backgroundColor: AppColors.controlSlateBlue,
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.share_rounded,
                            size: 14,
                            color: AppColors.controlSlateBlue,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Bagikan',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.controlSlateBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            color: AppColors.surfaceWhite,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Tracking • ${order.id}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      Text(
                        'ETA ${order.eta}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryLeafGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusPill(
                  label: 'GPS Aktif',
                  backgroundColor: AppColors.softGreen,
                  textColor: AppColors.primaryLeafGreen,
                ),
              ],
            ),
          ),

        // Driver & Actions Sheet
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.forestSlate,
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              'SR',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.driverName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${order.vehicle} • ★ 4.9',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.mutedText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => showAppToast(
                                context,
                                'Menghubungi driver ${order.driverName.split('(').first.trim()}...',
                              ),
                              icon: const Icon(Icons.call_rounded, size: 16),
                              label: const Text('Telepon'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: vm.toggleChat,
                              icon: const Icon(Icons.chat_rounded, size: 16),
                              label: Text(vm.chatOpen ? 'Tutup' : 'Chat'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: vm.toggleDocs,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            child: const Text('e-POD'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (vm.chatOpen) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryLeafGreen),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chat dengan Driver',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryLeafGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...vm.chatMessages.map(
                        (m) => Align(
                          alignment: m.fromCustomer
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            constraints: const BoxConstraints(maxWidth: 260),
                            decoration: BoxDecoration(
                              color: m.fromCustomer
                                  ? AppColors.primaryLeafGreen
                                  : const Color(0xFFF0F5F2),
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
                                        ? Colors.white
                                        : AppColors.forestSlate,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  m.time,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: m.fromCustomer
                                        ? Colors.white70
                                        : AppColors.subtleText,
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
                              controller: _chatController,
                              style: const TextStyle(fontSize: 12.5),
                              decoration: const InputDecoration(
                                hintText: 'Ketik pesan ke driver...',
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _sendMessage,
                            child: const Text('Kirim'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              if (vm.docsOpen) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.controlSlateBlue,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Dokumen Digital (${order.id})',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.controlSlateBlue,
                            ),
                          ),
                          InkWell(
                            onTap: vm.toggleDocs,
                            child: const Text(
                              'Tutup',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.subtleText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DocChip(
                            label: 'DO Digital',
                            ready: order.docs.doReady,
                          ),
                          _DocChip(
                            label: 'Surat Jalan',
                            ready: order.docs.suratJalan,
                          ),
                          _DocChip(
                            label: 'Foto Pickup Kebun',
                            ready: order.docs.fotoPickup,
                          ),
                          _DocChip(
                            label: order.docs.epod
                                ? 'e-POD Terverifikasi'
                                : 'Menunggu e-POD',
                            ready: order.docs.epod,
                          ),
                          _DocChip(
                            label: 'Berita Acara',
                            ready: order.docs.beritaAcara,
                          ),
                        ],
                      ),
                      if (order.pickupPhotoLabel.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Bukti Pickup: ${order.pickupPhotoLabel}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _showReportIssueDialog(context, order.id),
                  icon: const Icon(
                    Icons.report_problem_outlined,
                    size: 16,
                    color: AppColors.harvestGoldDark,
                  ),
                  label: const Text(
                    'Laporkan Kendala ke Admin',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.harvestGoldDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // 6-Stage Timeline Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Timeline Pengiriman Real-Time',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(_steps.length, (i) {
                        final reached = i <= order.stepIndex;
                        final isCurrent = i == order.stepIndex;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: reached
                                      ? AppColors.primaryLeafGreen
                                      : const Color(0xFFE6EEE9),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${i + 1}',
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
                                  _steps[i],
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: reached
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: reached
                                        ? AppColors.forestSlate
                                        : const Color(0xFF8A9D92),
                                  ),
                                ),
                              ),
                              if (isCurrent)
                                const StatusPill(
                                  label: 'Aktif',
                                  backgroundColor: AppColors.softGreen,
                                  textColor: AppColors.primaryLeafGreen,
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DocChip extends StatelessWidget {
  const _DocChip({required this.label, required this.ready});

  final String label;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: ready ? AppColors.softGreen : AppColors.softGold,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${ready ? '✓' : '•'} $label',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: ready ? AppColors.primaryLeafGreen : AppColors.harvestGoldText,
        ),
      ),
    );
  }
}
