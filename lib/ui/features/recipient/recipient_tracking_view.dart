import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Public Recipient Tracking & e-POD Confirmation Page (`/#/track/<order-id>`),
/// matching Slide 7 ("Penerima Barang: Konfirmasi dan POD").
class RecipientTrackingView extends StatefulWidget {
  const RecipientTrackingView({
    super.key,
    required this.viewModel,
    this.orderId,
  });

  final AppViewModel viewModel;
  final String? orderId;

  @override
  State<RecipientTrackingView> createState() => _RecipientTrackingViewState();
}

class _RecipientTrackingViewState extends State<RecipientTrackingView> {
  final _nameCtrl = TextEditingController(text: 'Bpk. Hendra (Lapak Induk B4)');
  final _noteCtrl = TextEditingController(
    text: 'Barang diterima lengkap, kondisi segar, berat sesuai',
  );
  String _condition = 'Baik & Lengkap';
  bool _signed = false;

  static const _steps = [
    'Order Dibuat',
    'Armada Dialokasikan',
    'Driver Menuju Kebun',
    'Pickup & Foto Muatan',
    'Dalam Perjalanan',
    'Diterima & e-POD Selesai',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final order = vm.findOrderById(widget.orderId);
        final isCompleted = order.status == OrderStatus.completed;

        return Scaffold(
          backgroundColor: AppColors.mintCanvas,
          body: Column(
            children: [
              // Clean Public Tracking Header
              Container(
                color: AppColors.forestSlate,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLeafGreen,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Sarana Hijau • Penerima',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'e-POD • ${order.id}',
                                      style: const TextStyle(
                                        color: AppColors.accentMintText,
                                        fontSize: 11,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: isCompleted
                              ? 'e-POD Terverifikasi'
                              : 'Dalam Perjalanan',
                          backgroundColor: isCompleted
                              ? AppColors.softGreen
                              : AppColors.softGold,
                          textColor: isCompleted
                              ? AppColors.primaryLeafGreen
                              : AppColors.harvestGoldText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 900;
                    final detailsPanel = _buildDetailsPanel(
                      context,
                      order,
                      isCompleted,
                    );
                    final mapWidget = RouteMapBanner(
                      height: isWide ? null : 240,
                      originCoords: (vm.booking.pickupLat, vm.booking.pickupLng),
                      destCoords: (vm.booking.dropoffLat, vm.booking.dropoffLng),
                      stopCoords: vm.booking.stopCoords,
                      routePath: vm.booking.routePath,
                      showLiveTruck: !isCompleted,
                      originLabel: order.pickup,
                      destLabel: order.dropoff,
                      bottomLeftText: isCompleted
                          ? 'Pengiriman Selesai • e-POD Terbit'
                          : 'Armada ${order.vehicle} menuju lokasi penerima',
                      bottomRightText: order.eta,
                    );

                    if (!isWide) {
                      return ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          mapWidget,
                          detailsPanel,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        SizedBox(
                          width: 460,
                          child: SingleChildScrollView(child: detailsPanel),
                        ),
                        const VerticalDivider(
                          width: 1,
                          color: AppColors.cardBorder,
                        ),
                        Expanded(child: mapWidget),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailsPanel(
    BuildContext context,
    ShipmentOrder order,
    bool isCompleted,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Order Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.commodity,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.forestSlate,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pengirim: ${order.customer}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.pickup} → ${order.dropoff}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.forestSlate,
                    ),
                  ),
                  const Divider(height: 20, color: AppColors.dividerLight),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Driver: ${order.driverName}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${order.weightKg} kg',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryLeafGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Recipient e-POD Confirmation Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCompleted
                    ? AppColors.primaryLeafGreen
                    : AppColors.harvestGold,
                width: 1.8,
              ),
            ),
            child: isCompleted
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryLeafGreen,
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Barang Diterima & e-POD Terbit',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryLeafGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        order.eta,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusPill(
                            label: '✓ DO Digital',
                            backgroundColor: AppColors.softGreen,
                            textColor: AppColors.primaryLeafGreen,
                          ),
                          StatusPill(
                            label: '✓ Surat Jalan',
                            backgroundColor: AppColors.softGreen,
                            textColor: AppColors.primaryLeafGreen,
                          ),
                          StatusPill(
                            label: '✓ e-POD Digital',
                            backgroundColor: AppColors.softGreen,
                            textColor: AppColors.primaryLeafGreen,
                          ),
                          StatusPill(
                            label: '✓ Berita Acara',
                            backgroundColor: AppColors.softGreen,
                            textColor: AppColors.primaryLeafGreen,
                          ),
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Konfirmasi Penerimaan Barang (e-POD)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Isi form ini saat armada tiba untuk menerbitkan bukti serah terima digital.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          labelText: 'Nama Penerima Barang',
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: _condition,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kondisi Muatan Tiba',
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.forestSlate,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Baik & Lengkap',
                            child: Text('Baik & Lengkap'),
                          ),
                          DropdownMenuItem(
                            value: 'Ada Susut / Kerusakan Ringan',
                            child: Text('Ada Susut / Kerusakan Ringan'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _condition = v);
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _noteCtrl,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          labelText: 'Catatan Serah Terima / Berita Acara',
                        ),
                      ),
                      const SizedBox(height: 12),
                      SignaturePadBox(
                        height: 110,
                        onSignatureChanged: (signed) =>
                            setState(() => _signed = signed),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () {
                          widget.viewModel.confirmRecipientDelivery(
                            orderId: order.id,
                            recipientName: _nameCtrl.text.trim().isEmpty
                                ? 'Penerima Barang'
                                : _nameCtrl.text.trim(),
                            conditionNote:
                                '$_condition • ${_noteCtrl.text.trim()}',
                            signed: _signed,
                          );
                          showAppToast(
                            context,
                            'Konfirmasi diterima! e-POD & Berita Acara ${order.id} telah terbit.',
                          );
                        },
                        icon: const Icon(Icons.task_alt_rounded, size: 18),
                        label: const Text(
                          'Konfirmasi Barang Diterima & Terbitkan e-POD',
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),

          // 6-Stage Timeline
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Status 6 Tahap Pengiriman',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestSlate,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(_steps.length, (i) {
                    final reached = i <= order.stepIndex;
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
    );
  }
}
