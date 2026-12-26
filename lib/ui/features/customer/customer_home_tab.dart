import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/data/services/maps_bridge.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/core/utils/formatters.dart';
import 'package:sarana_hijau/ui/core/widgets/shared_widgets.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

/// Deliveree-style Booking Panel with Google Places Autocomplete (Places API New),
/// tap-on-map pinning, and automatic Google Routes API distance/ETA calculation.
class CustomerHomeTab extends StatefulWidget {
  const CustomerHomeTab({
    super.key,
    required this.viewModel,
    this.showInlineMap = true,
  });

  final AppViewModel viewModel;
  final bool showInlineMap;

  @override
  State<CustomerHomeTab> createState() => _CustomerHomeTabState();
}

class _CustomerHomeTabState extends State<CustomerHomeTab> {
  late final TextEditingController _pickupCtrl;
  late final TextEditingController _dropoffCtrl;
  Timer? _debounce;

  String _activeSearchField = ''; // 'pickup' | 'dropoff' | ''
  List<PlaceSuggestion> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    _pickupCtrl = TextEditingController(text: widget.viewModel.booking.pickup);
    _dropoffCtrl = TextEditingController(
      text: widget.viewModel.booking.dropoff,
    );
  }

  @override
  void didUpdateWidget(covariant CustomerHomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final b = widget.viewModel.booking;
    if (_pickupCtrl.text != b.pickup && _activeSearchField != 'pickup') {
      _pickupCtrl.text = b.pickup;
    }
    if (_dropoffCtrl.text != b.dropoff && _activeSearchField != 'dropoff') {
      _dropoffCtrl.text = b.dropoff;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pickupCtrl.dispose();
    _dropoffCtrl.dispose();
    super.dispose();
  }

  void _onAddressChanged(String field, String value) {
    if (field == 'pickup') {
      widget.viewModel.updateBooking((d) => d.copyWith(pickup: value));
    } else {
      widget.viewModel.updateBooking((d) => d.copyWith(dropoff: value));
    }

    _debounce?.cancel();
    if (value.trim().length < 3) {
      setState(() {
        _activeSearchField = '';
        _suggestions = const [];
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final results = await fetchPlaceSuggestions(value);
      if (!mounted) return;
      setState(() {
        _activeSearchField = field;
        _suggestions = results;
      });
    });
  }

  Future<void> _selectSuggestion(
    String field,
    PlaceSuggestion suggestion,
  ) async {
    setState(() {
      _activeSearchField = '';
      _suggestions = const [];
    });

    final details = await fetchPlaceDetails(suggestion.placeId);
    if (!mounted) return;

    if (details != null) {
      if (field == 'pickup') {
        _pickupCtrl.text = details.address;
        await widget.viewModel.setPickupLocation(
          details.address,
          details.lat,
          details.lng,
        );
      } else {
        _dropoffCtrl.text = details.address;
        await widget.viewModel.setDropoffLocation(
          details.address,
          details.lat,
          details.lng,
        );
      }
      if (!mounted) return;
      showAppToast(
        context,
        'Rute & jarak diperbarui otomatis (${widget.viewModel.booking.distanceKm} km)!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final b = vm.booking;
    final isPertanian = vm.customerMode == CustomerMode.pertanian;
    final recommended = vm.recommendedVehicle;
    final breakdown = vm.calculatePriceBreakdown();

    final modeSwitcher = Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.forestSlate.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _FloatingModeChip(
                    label: 'Pertanian',
                    selected: isPertanian,
                    onTap: () => vm.setCustomerMode(CustomerMode.pertanian),
                  ),
                ),
                Expanded(
                  child: _FloatingModeChip(
                    label: 'Umum',
                    selected: !isPertanian,
                    onTap: () => vm.setCustomerMode(CustomerMode.umum),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          elevation: 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => vm.setCustomerTab(2),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.gps_fixed_rounded,
                    size: 15,
                    color: AppColors.primaryLeafGreen,
                  ),
                  SizedBox(width: 4),
                  Text(
                    '1 Aktif',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryLeafGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (widget.showInlineMap)
                RouteMapBanner(
                  height: 220,
                  originCoords: (b.pickupLat, b.pickupLng),
                  destCoords: (b.dropoffLat, b.dropoffLng),
                  stopCoords: b.stopCoords,
                  routePath: b.routePath,
                  showLiveTruck: false,
                  originLabel: 'Jemput Kebun',
                  destLabel: 'Tujuan Akhir',
                  bottomLeftText: vm.isComputingRoute
                      ? 'Menghitung rute jalan asli...'
                      : b.hasMultiStop
                          ? 'Multi-stop (${b.stops.length + 2} titik) • ${b.distanceKm} km'
                          : 'Rute Jalan • ${b.distanceKm} km',
                  bottomRightText: b.timeType == BookingTimeType.seharian
                      ? '10 Jam'
                      : b.formattedDuration,
                  topOverlay: modeSwitcher,
                  onMapTap: (lat, lng) async {
                    final msg = await vm.handleMapTap(lat, lng);
                    if (msg != null && context.mounted) {
                      showAppToast(context, msg);
                    }
                  },
                )
              else
                Container(
                  color: AppColors.surfaceWhite,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: modeSwitcher,
                ),

              // Booking Form Body
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Route Builder Card (Deliveree Style + Places Autocomplete + Tap-to-Pin)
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
                                    'Lokasi Jemput & Tujuan',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.forestSlate,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    vm.addStop();
                                    showAppToast(
                                      context,
                                      'Titik singgah (Multi-stop) ditambahkan',
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      '+ Multi-stop',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryLeafGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Pickup Field with Autocomplete & Pin Button
                            _AutocompleteRouteRow(
                              dotColor: AppColors.primaryLeafGreen,
                              hint: 'Cari alamat jemput (Google Places)...',
                              controller: _pickupCtrl,
                              pinActive: vm.mapPickMode == MapPickMode.pickup,
                              onChanged: (v) => _onAddressChanged('pickup', v),
                              onPinTap: () {
                                vm.setMapPickMode(MapPickMode.pickup);
                                showAppToast(
                                  context,
                                  'Ketuk lokasi mana saja di Google Maps untuk set Pin Jemput',
                                  backgroundColor: AppColors.controlSlateBlue,
                                );
                              },
                            ),
                            if (_activeSearchField == 'pickup' &&
                                _suggestions.isNotEmpty)
                              _SuggestionsBox(
                                suggestions: _suggestions,
                                onSelect: (s) => _selectSuggestion('pickup', s),
                              ),

                            // Dynamic Multi-stops
                            ...List.generate(b.stops.length, (i) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: _StopInputRow(
                                  hint: 'Titik Singgah ${i + 1}',
                                  initialValue: b.stops[i],
                                  fieldKey: 'stop-$i-${b.stops.length}',
                                  onChanged: (v) => vm.updateStop(i, v),
                                  onRemove: () => vm.removeStop(i),
                                ),
                              );
                            }),

                            const SizedBox(height: 8),

                            // Drop-off Field with Autocomplete & Pin Button
                            _AutocompleteRouteRow(
                              dotColor: const Color(0xFFD14343),
                              hint: 'Cari alamat tujuan (Google Places)...',
                              controller: _dropoffCtrl,
                              pinActive: vm.mapPickMode == MapPickMode.dropoff,
                              onChanged: (v) => _onAddressChanged('dropoff', v),
                              onPinTap: () {
                                vm.setMapPickMode(MapPickMode.dropoff);
                                showAppToast(
                                  context,
                                  'Ketuk lokasi mana saja di Google Maps untuk set Pin Tujuan',
                                  backgroundColor: AppColors.controlSlateBlue,
                                );
                              },
                            ),
                            if (_activeSearchField == 'dropoff' &&
                                _suggestions.isNotEmpty)
                              _SuggestionsBox(
                                suggestions: _suggestions,
                                onSelect: (s) =>
                                    _selectSuggestion('dropoff', s),
                              ),

                            const SizedBox(height: 12),
                            const Text(
                              'Akses Jalan Kebun / Lokasi Jemput:',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: RoadAccess.values.map((access) {
                                final selected = b.roadAccess == access;
                                return ChoiceChip(
                                  label: Text(
                                    access.label,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? AppColors.primaryLeafGreen
                                          : AppColors.mutedText,
                                    ),
                                  ),
                                  selected: selected,
                                  selectedColor: AppColors.softGreen,
                                  backgroundColor: AppColors.mintCanvas,
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.primaryLeafGreen
                                        : AppColors.cardBorder,
                                  ),
                                  onSelected: (_) => vm.updateBooking(
                                    (d) => d.copyWith(roadAccess: access),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Visual Vehicle Carousel (Deliveree Style)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Pilih Armada (Dimensi & Kapasitas)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestSlate,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${AppViewModel.vehicleCatalog.length} tipe',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryLeafGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softGold,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.harvestGold.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 15,
                            color: AppColors.harvestGoldText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              vm.recommendationReason,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.harvestGoldText,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 172,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: vm.vehicleCatalogList.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final v = vm.vehicleCatalogList[index];
                          final selected = b.selectedVehicleId == v.id;
                          final isRecommended = recommended.id == v.id;
                          final est = vm.calculatePriceBreakdown(vehicle: v);

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => vm.selectVehicle(v.id),
                            child: Container(
                              width: 168,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.softGreen
                                    : AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primaryLeafGreen
                                      : AppColors.cardBorder,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(
                                        Icons.local_shipping_rounded,
                                        size: 26,
                                        color: selected
                                            ? AppColors.primaryLeafGreen
                                            : AppColors.forestSlate,
                                      ),
                                      if (isRecommended)
                                        const Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: StatusPill(
                                              label: 'Rekomendasi',
                                              backgroundColor:
                                                  AppColors.softGold,
                                              textColor:
                                                  AppColors.harvestGoldText,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        v.shortName,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.forestSlate,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Maks ${(v.maxWeightKg / 1000).toStringAsFixed(1)} Ton • ${v.dimensions}',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.mutedText,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    formatRupiah(est.total),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryLeafGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Waktu & Jenis Sewa',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forestSlate,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: BookingTimeType.values.map((t) {
                        final selected = b.timeType == t;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right:
                                  t == BookingTimeType.values.last ? 0 : 8,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => vm.updateBooking(
                                (d) => d.copyWith(timeType: t),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.softGreen
                                      : AppColors.surfaceWhite,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryLeafGreen
                                        : AppColors.cardBorder,
                                    width: selected ? 1.6 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      t.label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: selected
                                            ? AppColors.primaryLeafGreen
                                            : AppColors.forestSlate,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      t.subtitle,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.mutedText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (b.timeType == BookingTimeType.terjadwal) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryLeafGreen
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Jadwal: ${b.scheduleTime}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryLeafGreen,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                final now = DateTime.now();
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: now.add(const Duration(days: 1)),
                                  firstDate: now,
                                  lastDate: now.add(const Duration(days: 60)),
                                );
                                if (date == null || !context.mounted) return;
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime:
                                      const TimeOfDay(hour: 5, minute: 0),
                                );
                                if (time == null || !context.mounted) return;
                                final hh =
                                    time.hour.toString().padLeft(2, '0');
                                final mm =
                                    time.minute.toString().padLeft(2, '0');
                                final formatted =
                                    '${date.day}/${date.month}/${date.year}, $hh:$mm WIB';
                                vm.updateBooking(
                                  (d) => d.copyWith(scheduleTime: formatted),
                                );
                                showAppToast(
                                  context,
                                  'Jadwal jemput diatur ke $formatted',
                                );
                              },
                              child: const Text('Ubah Tanggal & Jam'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Sticky Bottom Fixed-Price Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.surfaceWhite,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${vm.selectedVehicle.shortName} • ${b.distanceKm} km',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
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
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  vm.setCheckoutStep(1);
                  vm.setCustomerTab(1);
                },
                child: const Text('Lanjut →'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FloatingModeChip extends StatelessWidget {
  const _FloatingModeChip({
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
        padding: const EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLeafGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }
}

class _AutocompleteRouteRow extends StatelessWidget {
  const _AutocompleteRouteRow({
    required this.dotColor,
    required this.hint,
    required this.controller,
    required this.pinActive,
    required this.onChanged,
    required this.onPinTap,
  });

  final Color dotColor;
  final String hint;
  final TextEditingController controller;
  final bool pinActive;
  final ValueChanged<String> onChanged;
  final VoidCallback onPinTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(hintText: hint),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: 'Pilih titik di peta',
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onPinTap,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: pinActive
                    ? AppColors.controlSlateBlue
                    : AppColors.mintCanvas,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: pinActive
                      ? AppColors.controlSlateBlue
                      : AppColors.cardBorder,
                ),
              ),
              child: Icon(
                Icons.add_location_alt_rounded,
                size: 18,
                color: pinActive ? Colors.white : AppColors.primaryLeafGreen,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StopInputRow extends StatelessWidget {
  const _StopInputRow({
    required this.hint,
    required this.initialValue,
    required this.fieldKey,
    required this.onChanged,
    required this.onRemove,
  });

  final String hint;
  final String initialValue;
  final String fieldKey;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColors.harvestGold,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            key: ValueKey(fieldKey),
            initialValue: initialValue,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(hintText: hint),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded, size: 18),
          color: AppColors.mutedText,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          padding: EdgeInsets.zero,
          tooltip: 'Hapus titik singgah',
        ),
      ],
    );
  }
}

class _SuggestionsBox extends StatelessWidget {
  const _SuggestionsBox({
    required this.suggestions,
    required this.onSelect,
  });

  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6, left: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryLeafGreen),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestSlate.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: suggestions
            .map(
              (s) => InkWell(
                onTap: () => onSelect(s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 16,
                        color: AppColors.primaryLeafGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.forestSlate,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
