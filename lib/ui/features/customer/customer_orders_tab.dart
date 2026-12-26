import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/utils/formatters.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Deliveree-style Bookings screen with segmented tabs:
/// Aktif | Terjadwal | Selesai
class CustomerOrdersTab extends StatefulWidget {
  const CustomerOrdersTab({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<CustomerOrdersTab> createState() => _CustomerOrdersTabState();
}

class _CustomerOrdersTabState extends State<CustomerOrdersTab> {
  final TextEditingController _reviewCtrl = TextEditingController();

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final activeTab = viewModel.ordersFilterTab;
    final activeList = viewModel.customerActiveOrders;
    final scheduledList = viewModel.customerScheduledOrders;
    final completedList = viewModel.customerCompletedOrders;

    final displayed = switch (activeTab) {
      0 => activeList,
      1 => scheduledList,
      _ => completedList,
    };

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.surfaceWhite,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pemesanan Saya',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestSlate,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.mintCanvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: 'Aktif (${activeList.length})',
                        selected: activeTab == 0,
                        onTap: () => viewModel.setOrdersFilterTab(0),
                      ),
                    ),
                    Expanded(
                      child: _SegmentButton(
                        label: 'Terjadwal (${scheduledList.length})',
                        selected: activeTab == 1,
                        onTap: () => viewModel.setOrdersFilterTab(1),
                      ),
                    ),
                    Expanded(
                      child: _SegmentButton(
                        label: 'Selesai (${completedList.length})',
                        selected: activeTab == 2,
                        onTap: () => viewModel.setOrdersFilterTab(2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),
        Expanded(
          child: displayed.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada pemesanan pada tab ini.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: displayed.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final o = displayed[index];
                    final (bg, fg) = switch (o.status) {
                      OrderStatus.completed => (
                          AppColors.softGreen,
                          AppColors.primaryLeafGreen,
                        ),
                      OrderStatus.inTransit => (
                          AppColors.softBlue,
                          AppColors.controlSlateBlue,
                        ),
                      OrderStatus.pendingHybrid => (
                          AppColors.softGold,
                          AppColors.harvestGoldText,
                        ),
                    };

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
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
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusPill(
                                  label: o.status.label,
                                  backgroundColor: bg,
                                  textColor: fg,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              o.commodity,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.forestSlate,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${o.pickup} → ${o.dropoff}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.mutedText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                StatusPill(
                                  label: o.vehicle,
                                  backgroundColor: AppColors.dividerLight,
                                  textColor: AppColors.forestSlate,
                                ),
                                StatusPill(
                                  label: o.paymentMethod.label,
                                  backgroundColor: AppColors.softBlue,
                                  textColor: AppColors.controlSlateBlue,
                                ),
                              ],
                            ),
                            const Divider(
                              height: 18,
                              color: AppColors.dividerLight,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    formatRupiah(o.sellPrice),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryLeafGreen,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (o.status == OrderStatus.inTransit)
                                  ElevatedButton(
                                    onPressed: () =>
                                        viewModel.setCustomerTab(2),
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                    ),
                                    child: const Text('Lacak Live'),
                                  )
                                else
                                  OutlinedButton(
                                    onPressed: () {
                                      viewModel.setCustomerTab(0);
                                      showAppToast(
                                        context,
                                        'Siap membuat pesanan baru dengan rute serupa!',
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                    ),
                                    child: const Text('Pesan Lagi'),
                                  ),
                              ],
                            ),
                            if (o.status == OrderStatus.pendingHybrid &&
                                o.bids.isNotEmpty) ...[
                              const Divider(
                                height: 18,
                                color: AppColors.dividerLight,
                              ),
                              Text(
                                'Penawaran Vendor Masuk (${o.bids.length})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.harvestGoldText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...o.bids.map(
                                (bid) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintCanvas,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: AppColors.cardBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              bid.vendorName,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.forestSlate,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            formatRupiah(bid.offerPrice),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.primaryLeafGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${bid.vehicle} • ETA ${bid.etaPickup}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                      if (bid.note.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          bid.note,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.subtleText,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            minimumSize: const Size(0, 34),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                          ),
                                          onPressed: () {
                                            viewModel.acceptVendorBid(
                                              orderId: o.id,
                                              bidId: bid.id,
                                              approvedBy: 'Customer',
                                            );
                                            showAppToast(
                                              context,
                                              'Penawaran ${bid.vendorName} disetujui! Armada segera menuju lokasi.',
                                            );
                                          },
                                          child:
                                              const Text('Pilih Penawaran Ini'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (o.status == OrderStatus.completed) ...[
                              const Divider(
                                height: 18,
                                color: AppColors.dividerLight,
                              ),
                              const Text(
                                'Beri Rating Pengiriman:',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  ...List.generate(5, (i) {
                                    final star = i + 1;
                                    final currentRating = o.rating > 0
                                        ? o.rating
                                        : viewModel.ratingGiven;
                                    final filled = star <= currentRating;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () {
                                        viewModel.setRating(star);
                                        showAppToast(
                                          context,
                                          'Terima kasih! Rating $star bintang terpilih.',
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.star_rounded,
                                          size: 24,
                                          color: filled
                                              ? AppColors.harvestGold
                                              : const Color(0xFFD0DBD4),
                                        ),
                                      ),
                                    );
                                  }),
                                  if (viewModel.ratingGiven > 0 ||
                                      o.rating > 0) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '(${o.rating > 0 ? o.rating : viewModel.ratingGiven}/5)',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryLeafGreen,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (viewModel.reviewSubmitted ||
                                  o.reviewNote.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.softGreen,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '✓ Ulasan Anda: "${o.reviewNote.isNotEmpty ? o.reviewNote : (viewModel.reviewText.isEmpty ? 'Pengiriman tepat waktu & aman' : viewModel.reviewText)}"',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryLeafGreen,
                                    ),
                                  ),
                                )
                              else
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _reviewCtrl,
                                        style: const TextStyle(fontSize: 12),
                                        decoration: const InputDecoration(
                                          hintText:
                                              'Tulis ulasan kualitas pengiriman...',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (viewModel.ratingGiven == 0) {
                                          viewModel.setRating(5);
                                        }
                                        viewModel.submitReview(
                                          _reviewCtrl.text,
                                          orderId: o.id,
                                        );
                                        showAppToast(
                                          context,
                                          'Rating & ulasan pengiriman terkirim!',
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 40),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      child: const Text('Kirim'),
                                    ),
                                  ],
                                ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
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
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLeafGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.mutedText,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
