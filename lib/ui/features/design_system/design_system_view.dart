import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';

class DesignSystemView extends StatelessWidget {
  const DesignSystemView({super.key});

  static const _swatches = [
    ('Forest Slate', '#1B2A22', AppColors.forestSlate),
    ('Primary Green', '#1E6B45', AppColors.primaryLeafGreen),
    ('Sage Leaf', '#4B8B64', AppColors.sageGreen),
    ('Harvest Gold', '#D29C4A', AppColors.harvestGold),
    ('Control Blue', '#3D7098', AppColors.controlSlateBlue),
    ('Mint Canvas', '#F4F8F5', AppColors.mintCanvas),
  ];

  static const _flowSteps = [
    (
      '1',
      'Customer Buat Order',
      'Lokasi jemput kebun, multi-stop, tujuan, detail barang tani (berat, dimensi, ventilasi, packing), dan akses jalan.',
      AppColors.primaryLeafGreen,
    ),
    (
      '2',
      'Auto Pricing & Rekomendasi',
      'Sistem menghitung estimasi tarif berdasarkan rute, armada, karakter muatan, serta merekomendasikan tipe kendaraan ideal.',
      AppColors.primaryLeafGreen,
    ),
    (
      '3',
      'Pilih Armada / Penawaran Vendor',
      'Customer membandingkan penawaran beberapa vendor wilayah (harga, ketersediaan, pengalaman muatan pertanian).',
      AppColors.harvestGold,
    ),
    (
      '4',
      'Konfirmasi & Kontrol Hybrid',
      'Vendor menerima penugasan; Admin Sarana Hijau dapat memantau, memverifikasi, atau melakukan intervensi untuk rute/muatan khusus.',
      AppColors.controlSlateBlue,
    ),
    (
      '5',
      'Pickup & Live Tracking',
      'Driver unggah foto pickup & surat jalan, posisi armada terpantau real-time disertai fitur chat & notifikasi.',
      AppColors.primaryLeafGreen,
    ),
    (
      '6',
      'e-POD, Margin & Rating',
      'Penerima konfirmasi barang, e-POD & berita acara terbit, margin tercatat otomatis, dan customer memberi rating.',
      AppColors.forestSlate,
    ),
  ];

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
              // Color Tokens Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SISTEM DESAIN • SARANA HIJAU',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AppColors.primaryLeafGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Palet Warna, Identitas Peran & Alur 6 Tahap',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ketuk kartu warna untuk menyalin kode HEX. Sistem warna ini diturunkan langsung dari blueprint Marketplace Logistik Sarana Hijau.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900
                              ? 6
                              : constraints.maxWidth >= 560
                                  ? 3
                                  : 2;
                          return GridView.count(
                            crossAxisCount: cols,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.25,
                            children: _swatches.map((swatch) {
                              final (name, hex, color) = swatch;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: hex));
                                  showAppToast(
                                    context,
                                    'Kode warna $hex disalin!',
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border:
                                        Border.all(color: AppColors.cardBorder),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: Container(color: color),
                                      ),
                                      Container(
                                        color: AppColors.mintCanvas,
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.forestSlate,
                                              ),
                                            ),
                                            Text(
                                              hex,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.mutedText,
                                              ),
                                            ),
                                          ],
                                        ),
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

              // 6-Step Hybrid Marketplace Flow
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alur Pemesanan Hybrid Marketplace (End-to-End)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestSlate,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900
                              ? 3
                              : constraints.maxWidth >= 560
                                  ? 2
                                  : 1;
                          final itemWidth =
                              (constraints.maxWidth - (cols - 1) * 12) / cols;

                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: _flowSteps.map((step) {
                              final (numStr, title, desc, color) = step;
                              return SizedBox(
                                width: itemWidth,
                                child: Card(
                                  color: AppColors.mintCanvas,
                                  clipBehavior: Clip.antiAlias,
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        left: BorderSide(color: color, width: 4),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 24,
                                              height: 24,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: color,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                numStr,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                title,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.forestSlate,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          desc,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.mutedText,
                                            height: 1.45,
                                          ),
                                        ),
                                      ],
                                    ),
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
            ],
          ),
        ),
      ),
    );
  }
}
