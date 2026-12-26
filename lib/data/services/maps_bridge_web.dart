import 'dart:convert';
import 'dart:js_interop';

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.description,
  });

  final String placeId;
  final String description;
}

class PlaceDetailsResult {
  const PlaceDetailsResult({
    required this.address,
    required this.lat,
    required this.lng,
  });

  final String address;
  final double lat;
  final double lng;
}

class ComputedRouteResult {
  const ComputedRouteResult({
    required this.distanceKm,
    required this.durationMinutes,
    required this.path,
  });

  final int distanceKm;
  final int durationMinutes;
  final List<(double, double)> path;
}

@JS('saranaMapsAutocomplete')
external JSPromise<JSString> _jsAutocomplete(JSString query);

@JS('saranaMapsPlaceDetails')
external JSPromise<JSString> _jsPlaceDetails(JSString placeId);

@JS('saranaMapsComputeRoute')
external JSPromise<JSString> _jsComputeRoute(JSString payloadJson);

Future<List<PlaceSuggestion>> fetchPlaceSuggestions(String query) async {
  try {
    final raw = (await _jsAutocomplete(query.toJS).toDart).toDart;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map(
          (item) => PlaceSuggestion(
            placeId: (item['placeId'] ?? '') as String,
            description: (item['description'] ?? '') as String,
          ),
        )
        .where((s) => s.placeId.isNotEmpty && s.description.isNotEmpty)
        .toList();
  } catch (_) {
    return const [];
  }
}

Future<PlaceDetailsResult?> fetchPlaceDetails(String placeId) async {
  try {
    final raw = (await _jsPlaceDetails(placeId.toJS).toDart).toDart;
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic>) return null;
    final lat = (data['lat'] as num?)?.toDouble();
    final lng = (data['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return PlaceDetailsResult(
      address: (data['address'] ?? '') as String,
      lat: lat,
      lng: lng,
    );
  } catch (_) {
    return null;
  }
}

Future<ComputedRouteResult?> computeDrivingRoute({
  required double originLat,
  required double originLng,
  required double destLat,
  required double destLng,
  List<(double, double)> stops = const [],
}) async {
  try {
    final payload = jsonEncode({
      'originLat': originLat,
      'originLng': originLng,
      'destLat': destLat,
      'destLng': destLng,
      'stops': stops.map((s) => {'lat': s.$1, 'lng': s.$2}).toList(),
    });
    final raw = (await _jsComputeRoute(payload.toJS).toDart).toDart;
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic>) return null;

    final distMeters = (data['distanceMeters'] as num?)?.toDouble() ?? 0;
    final durMillis = (data['durationMillis'] as num?)?.toDouble() ?? 0;
    final rawPath = (data['path'] as List<dynamic>?) ?? const [];

    final path = <(double, double)>[];
    for (final pt in rawPath) {
      if (pt is List<dynamic> && pt.length >= 2) {
        final lat = (pt[0] as num?)?.toDouble();
        final lng = (pt[1] as num?)?.toDouble();
        if (lat != null && lng != null) {
          path.add((lat, lng));
        }
      }
    }

    return ComputedRouteResult(
      distanceKm: (distMeters / 1000).round().clamp(1, 5000),
      durationMinutes: (durMillis / 60000).round().clamp(5, 10000),
      path: path,
    );
  } catch (_) {
    return null;
  }
}
