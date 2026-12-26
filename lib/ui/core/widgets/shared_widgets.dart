import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart' as ll;
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';

/// Supplied at build/run time via `--dart-define=GOOGLE_MAPS_API_KEY=...`.
const String kGoogleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

void showAppToast(
  BuildContext context,
  String message, {
  Color backgroundColor = AppColors.primaryLeafGreen,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

/// Interactive route map rendering official Google Maps (`google_maps_flutter`)
/// with real Google Routes road-following polylines and tap-to-pin support,
/// plus a safe OpenStreetMap fallback for keyless test runs.
class RouteMapBanner extends StatefulWidget {
  const RouteMapBanner({
    super.key,
    this.height,
    this.originCoords = (-7.2246, 110.3712),
    this.destCoords = (-6.2906, 106.8669),
    this.stopCoords = const [],
    this.routePath = const [],
    this.showLiveTruck = true,
    this.originLabel = 'Kebun Bandungan',
    this.destLabel = 'Pasar Induk JKT',
    this.bottomLeftText = 'Ventilasi OK • Terpal Terpasang',
    this.bottomRightText = '1.400 kg',
    this.topOverlay,
    this.onMapTap,
  });

  final double? height;
  final (double, double) originCoords;
  final (double, double) destCoords;
  final List<(double, double)> stopCoords;
  final List<(double, double)> routePath;
  final bool showLiveTruck;
  final String originLabel;
  final String destLabel;
  final String bottomLeftText;
  final String bottomRightText;
  final Widget? topOverlay;
  final void Function(double lat, double lng)? onMapTap;

  @override
  State<RouteMapBanner> createState() => _RouteMapBannerState();
}

class _RouteMapBannerState extends State<RouteMapBanner> {
  final Completer<gmaps.GoogleMapController> _gmapCompleter =
      Completer<gmaps.GoogleMapController>();
  final osm.MapController _osmController = osm.MapController();
  double _zoom = 7.2;

  static const _liveTruckCoords = (-6.5450, 108.1650); // Tol Cipali KM 142

  bool get _useGoogleMaps => kGoogleMapsApiKey.isNotEmpty;

  @override
  void didUpdateWidget(covariant RouteMapBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.originCoords != widget.originCoords ||
        oldWidget.destCoords != widget.destCoords ||
        oldWidget.stopCoords.length != widget.stopCoords.length ||
        oldWidget.routePath.length != widget.routePath.length) {
      unawaited(_fitCameraToRoute());
    }
  }

  List<ll.LatLng> _allOsmRoutePoints() {
    if (widget.routePath.isNotEmpty) {
      return widget.routePath.map((p) => ll.LatLng(p.$1, p.$2)).toList();
    }
    return <ll.LatLng>[
      ll.LatLng(widget.originCoords.$1, widget.originCoords.$2),
      ...widget.stopCoords.map((s) => ll.LatLng(s.$1, s.$2)),
      if (widget.showLiveTruck)
        ll.LatLng(_liveTruckCoords.$1, _liveTruckCoords.$2),
      ll.LatLng(widget.destCoords.$1, widget.destCoords.$2),
    ];
  }

  osm.LatLngBounds _computeOsmBounds(List<ll.LatLng> points) {
    var minLat = widget.originCoords.$1;
    var maxLat = widget.originCoords.$1;
    var minLng = widget.originCoords.$2;
    var maxLng = widget.originCoords.$2;

    void include(double lat, double lng) {
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }

    include(widget.destCoords.$1, widget.destCoords.$2);
    for (final s in widget.stopCoords) {
      include(s.$1, s.$2);
    }
    for (final p in points) {
      include(p.latitude, p.longitude);
    }
    // Avoid zero-area bounds if origin == destination
    if ((maxLat - minLat).abs() < 0.02) {
      minLat -= 0.02;
      maxLat += 0.02;
    }
    if ((maxLng - minLng).abs() < 0.02) {
      minLng -= 0.02;
      maxLng += 0.02;
    }
    return osm.LatLngBounds(
      ll.LatLng(minLat, minLng),
      ll.LatLng(maxLat, maxLng),
    );
  }

  Future<void> _fitCameraToRoute() async {
    final pts = _allOsmRoutePoints();
    final bounds = _computeOsmBounds(pts);

    if (_useGoogleMaps) {
      if (!_gmapCompleter.isCompleted) return;
      final controller = await _gmapCompleter.future;
      await controller.animateCamera(
        gmaps.CameraUpdate.newLatLngBounds(
          gmaps.LatLngBounds(
            southwest: gmaps.LatLng(
              bounds.southWest.latitude,
              bounds.southWest.longitude,
            ),
            northeast: gmaps.LatLng(
              bounds.northEast.latitude,
              bounds.northEast.longitude,
            ),
          ),
          48,
        ),
      );
      return;
    }

    try {
      _osmController.fitCamera(
        osm.CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(44, 72, 64, 66),
          maxZoom: 13.5,
        ),
      );
    } catch (_) {
      // Ignore if map controller is not yet attached
    }
  }

  Future<void> _zoomBy(double delta) async {
    final next = (_zoom + delta).clamp(4.0, 16.0);
    setState(() => _zoom = next);
    _osmController.move(_osmController.camera.center, next);
  }

  Widget _buildGoogleMap() {
    final gmapPath = widget.routePath.isNotEmpty
        ? widget.routePath.map((p) => gmaps.LatLng(p.$1, p.$2)).toList()
        : <gmaps.LatLng>[
            gmaps.LatLng(widget.originCoords.$1, widget.originCoords.$2),
            ...widget.stopCoords.map((s) => gmaps.LatLng(s.$1, s.$2)),
            if (widget.showLiveTruck)
              gmaps.LatLng(_liveTruckCoords.$1, _liveTruckCoords.$2),
            gmaps.LatLng(widget.destCoords.$1, widget.destCoords.$2),
          ];

    final markers = <gmaps.Marker>{
      gmaps.Marker(
        markerId: const gmaps.MarkerId('origin'),
        position: gmaps.LatLng(widget.originCoords.$1, widget.originCoords.$2),
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueGreen,
        ),
        infoWindow: gmaps.InfoWindow(
          title: widget.originLabel,
          snippet: 'Titik Jemput',
        ),
      ),
      ...widget.stopCoords.asMap().entries.map(
            (entry) => gmaps.Marker(
              markerId: gmaps.MarkerId('stop_${entry.key}'),
              position: gmaps.LatLng(entry.value.$1, entry.value.$2),
              icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
                gmaps.BitmapDescriptor.hueOrange,
              ),
              infoWindow: gmaps.InfoWindow(
                title: 'Titik Singgah ${entry.key + 1}',
                snippet: 'Multi-stop',
              ),
            ),
          ),
      if (widget.showLiveTruck)
        gmaps.Marker(
          markerId: const gmaps.MarkerId('live_truck'),
          position: gmaps.LatLng(_liveTruckCoords.$1, _liveTruckCoords.$2),
          icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
            gmaps.BitmapDescriptor.hueAzure,
          ),
          infoWindow: const gmaps.InfoWindow(
            title: 'Armada CDE (64 km/j)',
            snippet: 'Tol Cipali KM 142',
          ),
        ),
      gmaps.Marker(
        markerId: const gmaps.MarkerId('destination'),
        position: gmaps.LatLng(widget.destCoords.$1, widget.destCoords.$2),
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueRed,
        ),
        infoWindow: gmaps.InfoWindow(
          title: widget.destLabel,
          snippet: 'Tujuan Akhir',
        ),
      ),
    };

    final polylines = <gmaps.Polyline>{
      gmaps.Polyline(
        polylineId: const gmaps.PolylineId('active_route'),
        points: gmapPath,
        color: AppColors.primaryLeafGreen,
        width: 5,
      ),
    };

    return gmaps.GoogleMap(
      initialCameraPosition: gmaps.CameraPosition(
        target: gmaps.LatLng(
          (widget.originCoords.$1 + widget.destCoords.$1) / 2,
          (widget.originCoords.$2 + widget.destCoords.$2) / 2,
        ),
        zoom: 6.2,
      ),
      markers: markers,
      polylines: polylines,
      zoomControlsEnabled: true,
      mapToolbarEnabled: false,
      myLocationButtonEnabled: false,
      onTap: (pos) => widget.onMapTap?.call(pos.latitude, pos.longitude),
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
      },
      onMapCreated: (controller) {
        if (!_gmapCompleter.isCompleted) {
          _gmapCompleter.complete(controller);
        }
        unawaited(_fitCameraToRoute());
      },
    );
  }

  Widget _buildOsmFallbackMap() {
    final routePoints = _allOsmRoutePoints();
    final bounds = _computeOsmBounds(routePoints);

    return osm.FlutterMap(
      mapController: _osmController,
      options: osm.MapOptions(
        initialCameraFit: osm.CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(44, 72, 64, 66),
          maxZoom: 13.5,
        ),
        minZoom: 4,
        maxZoom: 16,
        onTap: (_, pt) => widget.onMapTap?.call(pt.latitude, pt.longitude),
        onPositionChanged: (camera, _) {
          _zoom = camera.zoom;
        },
      ),
      children: [
        osm.TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'id.saranahijau.app',
        ),
        osm.PolylineLayer(
          polylines: [
            osm.Polyline(
              points: routePoints,
              strokeWidth: 4.5,
              color: AppColors.primaryLeafGreen,
            ),
          ],
        ),
        osm.MarkerLayer(
          markers: [
            _buildOsmPinMarker(
              point: ll.LatLng(widget.originCoords.$1, widget.originCoords.$2),
              color: AppColors.primaryLeafGreen,
              icon: Icons.agriculture_rounded,
              label: widget.originLabel,
            ),
            ...widget.stopCoords.asMap().entries.map(
                  (entry) => _buildOsmPinMarker(
                    point: ll.LatLng(entry.value.$1, entry.value.$2),
                    color: AppColors.harvestGold,
                    icon: Icons.flag_rounded,
                    label: 'Stop ${entry.key + 1}',
                  ),
                ),
            if (widget.showLiveTruck)
              _buildOsmPinMarker(
                point: ll.LatLng(_liveTruckCoords.$1, _liveTruckCoords.$2),
                color: AppColors.controlSlateBlue,
                icon: Icons.local_shipping_rounded,
                label: 'Armada CDE (64 km/j)',
              ),
            _buildOsmPinMarker(
              point: ll.LatLng(widget.destCoords.$1, widget.destCoords.$2),
              color: const Color(0xFFD14343),
              icon: Icons.storefront_rounded,
              label: widget.destLabel,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapStack = Stack(
      children: [
        Positioned.fill(
          child: _useGoogleMaps ? _buildGoogleMap() : _buildOsmFallbackMap(),
        ),

        if (widget.topOverlay != null)
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: widget.topOverlay!,
          ),

        if (!_useGoogleMaps)
          Positioned(
            right: 12,
            bottom: 58,
            child: Column(
              children: [
                _MapControlButton(
                  icon: Icons.add_rounded,
                  onTap: () => _zoomBy(1.0),
                ),
                const SizedBox(height: 6),
                _MapControlButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _zoomBy(-1.0),
                ),
              ],
            ),
          ),

        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.forestSlate.withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.bottomLeftText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryLeafGreen,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.bottomRightText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestSlate,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (widget.height != null) {
      return SizedBox(
        height: widget.height,
        width: double.infinity,
        child: mapStack,
      );
    }
    return mapStack;
  }

  osm.Marker _buildOsmPinMarker({
    required ll.LatLng point,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return osm.Marker(
      point: point,
      width: 140,
      height: 56,
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.forestSlate,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 14),
          ),
        ],
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 18, color: AppColors.forestSlate),
        ),
      ),
    );
  }
}

/// Interactive touch/mouse digital signature pad for e-POD confirmation (Slide 3, 5, 7, 8).
class SignaturePadBox extends StatefulWidget {
  const SignaturePadBox({
    super.key,
    required this.onSignatureChanged,
    this.height = 120,
  });

  final ValueChanged<bool> onSignatureChanged;
  final double height;

  @override
  State<SignaturePadBox> createState() => _SignaturePadBoxState();
}

class _SignaturePadBoxState extends State<SignaturePadBox> {
  final List<List<Offset>> _strokes = [];

  bool get _hasStrokes => _strokes.any((s) => s.length >= 2);

  void _clear() {
    setState(() => _strokes.clear());
    widget.onSignatureChanged(false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _hasStrokes
                    ? '✓ Tanda Tangan Digital Terekam'
                    : 'Tanda Tangan Penerima (Gores di kotak)',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _hasStrokes
                      ? AppColors.primaryLeafGreen
                      : AppColors.mutedText,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_hasStrokes)
              InkWell(
                onTap: _clear,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'Hapus',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.harvestGoldDark,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.mintCanvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hasStrokes
                  ? AppColors.primaryLeafGreen
                  : AppColors.inputBorder,
              width: _hasStrokes ? 1.5 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: GestureDetector(
              onPanStart: (details) {
                setState(() {
                  _strokes.add([details.localPosition]);
                });
              },
              onPanUpdate: (details) {
                if (_strokes.isEmpty) return;
                setState(() {
                  _strokes.last.add(details.localPosition);
                });
                widget.onSignatureChanged(_hasStrokes);
              },
              child: CustomPaint(
                painter: _SignaturePainter(_strokes),
                child: _hasStrokes
                    ? const SizedBox.expand()
                    : const Center(
                        child: Text(
                          'Tanda tangan di sini',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.subtleText,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.strokes);

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.forestSlate
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

/// Clean, flat geometric interlocking-S ribbon monogram for Sarana Hijau.
/// Intentionally bare (no enclosing box, no gradient, no drop shadow) for a
/// restrained, timeless brand mark.
class SaranaHijauMark extends StatelessWidget {
  const SaranaHijauMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SaranaHijauMarkPainter(),
      ),
    );
  }
}

class _SaranaHijauMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = w * 0.165;

    final topPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final bottomPaint = Paint()
      ..color = const Color(0xFF4CC986)
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Upper interlocking S-ribbon (pure white)
    final upper = Path()
      ..moveTo(w * 0.78, h * 0.22)
      ..cubicTo(w * 0.44, h * 0.10, w * 0.16, h * 0.24, w * 0.24, h * 0.45)
      ..cubicTo(w * 0.30, h * 0.58, w * 0.52, h * 0.52, w * 0.64, h * 0.50);
    canvas.drawPath(upper, topPaint);

    // Lower 180-degree symmetric interlocking S-ribbon (fresh flat emerald)
    final lower = Path()
      ..moveTo(w * 0.22, h * 0.78)
      ..cubicTo(w * 0.56, h * 0.90, w * 0.84, h * 0.76, w * 0.76, h * 0.55)
      ..cubicTo(w * 0.70, h * 0.42, w * 0.48, h * 0.48, w * 0.36, h * 0.50);
    canvas.drawPath(lower, bottomPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Minimalist horizontal brand lockup: bare geometric monogram + clean wordmark.
class SaranaHijauLogo extends StatelessWidget {
  const SaranaHijauLogo({
    super.key,
    this.subtitle,
    this.markSize = 26,
  });

  final String? subtitle;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SaranaHijauMark(size: markSize),
        const SizedBox(width: 9),
        const Text(
          'Sarana Hijau',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.45,
            height: 1.0,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(width: 8),
          Container(
            width: 1,
            height: 13,
            color: Colors.white.withValues(alpha: 0.22),
          ),
          const SizedBox(width: 8),
          Text(
            subtitle!,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ],
    );
  }
}


