import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/utils/formatters.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Deliveree-style 2-step checkout:
/// Step 1: Detail Muatan Tani & Layanan Tambahan (Add-ons with per-item prices)
/// Step 2: Rincian Harga Transparan (Fixed Price / Vendor Comparison) + Metode Bayar
class CustomerBookTab extends StatelessWidget {
  const CustomerBookTab({super.key, required this.viewModel});

  final AppViewModel viewModel;

  static const _cargoTypes = [
    'Hasil Kebun / Buah & Sayur',
    'Bibit & Benih Tanaman',
    'Pupuk & Sarpras Tani',
    'Barang Umum',
  ];

  static const _packingTypes = [
    'Keranjang Plastik',
    'Karung 50kg',
    'Krat Kayu',
    'Polibag / Rak Bibit',
  ];

  @override
  Widget build(BuildContext context) {
    final step = viewModel.checkoutStep;

    return Column(
      children: [
        // Sticky Stepper Header
        Container(
          color: AppColors.surfaceWhite,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      step == 1
                          ? 'Layanan Tambahan & Muatan'
                          : 'Ringkasan Harga & Bayar',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forestSlate,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tahap $step/2',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryLeafGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLeafGreen,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: step >= 2
                            ? AppColors.primaryLeafGreen
                            : const Color(0xFFDCE6DF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.cardBorder),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              if (step == 1) _buildStep1AddonsAndCargo(),
              if (step == 2) _buildStep2PriceAndConfirm(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep1AddonsAndCargo() {
    final b = viewModel.booking;
    final selectedVehicle = viewModel.selectedVehicle;
    final recommended = viewModel.recommendedVehicle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Overweight warning banner with 1-tap auto-upgrade
        if (viewModel.isOverweightForSelectedVehicle) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.softGold,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.harvestGold),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.harvestGoldText,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Berat ${b.weightKg} kg melebihi kapasitas ${selectedVehicle.shortName} (${selectedVehicle.maxWeightKg} kg).',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.harvestGoldText,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => viewModel.selectVehicle(recommended.id),
                  child: Text('Ganti ${recommended.shortName}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Deliveree-style Layanan Tambahan (Add-ons with transparent prices)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Layanan Tambahan (Add-ons)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLeafGreen,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pilih layanan ekstra sesuai kebutuhan muatan kebun/tani Anda.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.mutedText),
                ),
                const SizedBox(height: 8),
                _AddonTile(
                  title: 'Tenaga Bongkar Muat (Kuli)',
                  subtitle: 'Bantuan angkat di kebun & pasar tujuan',
                  priceText: '+Rp 150.000',
                  value: b.needKuli,
                  onChanged: (v) =>
                      viewModel.updateBooking((d) => d.copyWith(needKuli: v)),
                ),
                _AddonTile(
                  title: 'Bak Berventilasi / Rak Bibit',
                  subtitle: 'Sirkulasi udara optimal agar buah/bibit tetap segar',
                  priceText: '+Rp 75.000',
                  value: b.needVentilasi,
                  onChanged: (v) => viewModel
                      .updateBooking((d) => d.copyWith(needVentilasi: v)),
                ),
                _AddonTile(
                  title: 'Terpal Anti Hujan Dobel',
                  subtitle: 'Perlindungan penuh dari hujan & panas matahari',
                  priceText: '+Rp 50.000',
                  value: b.needTerpal,
                  onChanged: (v) =>
                      viewModel.updateBooking((d) => d.copyWith(needTerpal: v)),
                ),
                _AddonTile(
                  title: 'Pendingin / Reefer Suhu Terkontrol',
                  subtitle: 'Untuk komoditas segar sensitif suhu tinggi',
                  priceText: '+Rp 350.000',
                  value: b.needPendingin,
                  onChanged: (v) => viewModel
                      .updateBooking((d) => d.copyWith(needPendingin: v)),
                ),
                _AddonTile(
                  title: 'Asuransi Muatan Hasil Tani',
                  subtitle: 'Perlindungan kerusakan & risiko perjalanan',
                  priceText: '+Rp 45.000',
                  value: b.needAsuransi,
                  onChanged: (v) => viewModel
                      .updateBooking((d) => d.copyWith(needAsuransi: v)),
                ),
                _AddonTile(
                  title: 'Pengembalian Surat Jalan (DO/POD Fisik)',
                  subtitle: 'Dokumen asli bertanda tangan dikirim kembali',
                  priceText: '+Rp 35.000',
                  value: b.needReturnSuratJalan,
                  isLast: true,
                  onChanged: (v) => viewModel.updateBooking(
                    (d) => d.copyWith(needReturnSuratJalan: v),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Detail Muatan Pertanian
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detail Muatan Pertanian',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _cargoTypes.contains(b.cargoType)
                      ? b.cargoType
                      : _cargoTypes.first,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Jenis Komoditas',
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.forestSlate,
                  ),
                  items: _cargoTypes
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      viewModel.updateBooking((d) => d.copyWith(cargoType: v));
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Perkiraan Berat Muatan',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.mutedText),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatNumberId(b.weightKg)} kg',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryLeafGreen,
                      ),
                    ),
                  ],
                ),
                Slider(
                  min: 300,
                  max: 7500,
                  divisions: 72,
                  value: b.weightKg.toDouble().clamp(300, 7500),
                  activeColor: AppColors.primaryLeafGreen,
                  onChanged: (val) => viewModel.updateBooking(
                    (d) => d.copyWith(weightKg: (val / 100).round() * 100),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: ValueKey('height-${b.heightCm}'),
                        initialValue: b.heightCm.toString(),
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          labelText: 'Tinggi (cm)',
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v);
                          if (parsed != null) {
                            viewModel.updateBooking(
                              (d) => d.copyWith(heightCm: parsed),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _packingTypes.contains(b.packing)
                            ? b.packing
                            : _packingTypes.first,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Packing',
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.forestSlate,
                        ),
                        items: _packingTypes
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(p, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            viewModel.updateBooking(
                              (d) => d.copyWith(packing: v),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => viewModel.setCustomerTab(0),
                child: const Text('← Ubah Rute'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => viewModel.setCheckoutStep(2),
                child: const Text('Rincian Harga →'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2PriceAndConfirm(BuildContext context) {
    final b = viewModel.booking;
    final vendor = viewModel.vendors.firstWhere(
      (v) => v.id == b.selectedVendorId,
      orElse: () => viewModel.vendors.first,
    );
    final breakdown = viewModel.calculatePriceBreakdown(
      vendorFactor: b.useInstantFixedPrice ? 1.0 : vendor.priceFactor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hybrid Booking Mode Switch: Instant Fixed Price (Deliveree) vs Compare Vendors (Sarana Hijau)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mode Pemesanan (Hybrid Marketplace)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SelectableOption(
                        label: 'Pesan Instan (Harga Pasti)',
                        selected: b.useInstantFixedPrice,
                        onTap: () => viewModel.updateBooking(
                          (d) => d.copyWith(useInstantFixedPrice: true),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SelectableOption(
                        label: 'Pilih Vendor Wilayah',
                        selected: !b.useInstantFixedPrice,
                        onTap: () => viewModel.updateBooking(
                          (d) => d.copyWith(useInstantFixedPrice: false),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        if (!b.useInstantFixedPrice) ...[
          const SizedBox(height: 12),
          ...viewModel.vendors.take(3).map((v) {
            final vPrice =
                viewModel.calculatePriceBreakdown(vendorFactor: v.priceFactor);
            final selected = b.selectedVendorId == v.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => viewModel.updateBooking(
                  (d) => d.copyWith(selectedVendorId: v.id),
                ),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? AppColors.primaryLeafGreen
                          : AppColors.cardBorder,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.name,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${v.pool} • ★ ${v.rating}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatRupiah(vPrice.total),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryLeafGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 12),

        // Deliveree-style Transparent Price Breakdown Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Rincian Harga Transparan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      label: b.timeType.label,
                      backgroundColor: AppColors.softGreen,
                      textColor: AppColors.primaryLeafGreen,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _PriceLine(
                  label: b.timeType == BookingTimeType.seharian
                      ? 'Sewa Seharian (${viewModel.selectedVehicle.shortName})'
                      : 'Tarif Dasar (${viewModel.selectedVehicle.shortName})',
                  amount: breakdown.baseFare,
                ),
                if (breakdown.distanceFare > 0)
                  _PriceLine(
                    label: 'Tarif Jarak (${b.distanceKm} km)',
                    amount: breakdown.distanceFare,
                  ),
                if (breakdown.multiStopFee > 0)
                  _PriceLine(
                    label: 'Multi-stop (${b.stops.length} titik singgah)',
                    amount: breakdown.multiStopFee,
                  ),
                if (breakdown.addonsFee > 0)
                  _PriceLine(
                    label: 'Layanan Tambahan (Add-ons)',
                    amount: breakdown.addonsFee,
                  ),
                if (breakdown.roadAccessFee > 0)
                  _PriceLine(
                    label: 'Biaya Medan (${b.roadAccess.label})',
                    amount: breakdown.roadAccessFee,
                  ),
                const Divider(height: 18, color: AppColors.cardBorder),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Total Harga Pasti',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forestSlate,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatRupiah(breakdown.total),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryLeafGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Payment Method Selector (Deliveree Style)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Metode Pembayaran',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestSlate,
                  ),
                ),
                const SizedBox(height: 8),
                ...PaymentMethod.values.map((pm) {
                  final selected = b.paymentMethod == pm;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => viewModel
                        .updateBooking((d) => d.copyWith(paymentMethod: pm)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 20,
                            color: selected
                                ? AppColors.primaryLeafGreen
                                : AppColors.subtleText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              pm.label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppColors.forestSlate,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => viewModel.setCheckoutStep(1),
                child: const Text('← Ubah Add-on'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final newId = viewModel.submitCustomerOrder();
                  showAppToast(
                    context,
                    'Order $newId berhasil dibuat! Tersinkron ke Vendor & Admin.',
                  );
                },
                child: const Text('Pesan Armada Sekarang'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddonTile extends StatelessWidget {
  const _AddonTile({
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.value,
    required this.onChanged,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final String priceText;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Checkbox(
                  value: value,
                  activeColor: AppColors.primaryLeafGreen,
                  visualDensity: VisualDensity.compact,
                  onChanged: (v) => onChanged(v ?? false),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  priceText,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: value
                        ? AppColors.primaryLeafGreen
                        : AppColors.subtleText,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isLast) const Divider(height: 1, color: AppColors.dividerLight),
      ],
    );
  }
}

class _SelectableOption extends StatelessWidget {
  const _SelectableOption({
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
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.softGreen : AppColors.mintCanvas,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.primaryLeafGreen
                : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryLeafGreen : AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatRupiah(amount),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.forestSlate,
            ),
          ),
        ],
      ),
    );
  }
}
