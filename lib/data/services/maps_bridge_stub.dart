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

Future<List<PlaceSuggestion>> fetchPlaceSuggestions(String query) async =>
    const [];

Future<PlaceDetailsResult?> fetchPlaceDetails(String placeId) async => null;

Future<ComputedRouteResult?> computeDrivingRoute({
  required double originLat,
  required double originLng,
  required double destLat,
  required double destLng,
  List<(double, double)> stops = const [],
}) async =>
    null;
