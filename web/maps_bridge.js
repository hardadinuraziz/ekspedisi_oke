// Modern Google Maps JS API bridge for Flutter Web:
// - Places API (New): AutocompleteSuggestion + Place.fetchFields
// - Routes API (JS): Route.computeRoutes with fast timeout + dual OSRM/OSM
//   road-following fallbacks so mobile 4G never hangs on a straight line.
(function () {
  let sessionToken = null;
  const predictionCache = new Map();

  function withTimeout(promise, ms) {
    return Promise.race([
      promise,
      new Promise((_, reject) =>
        setTimeout(() => reject(new Error("timeout")), ms)
      ),
    ]);
  }

  async function ensureGoogleReady(timeoutMs = 1500) {
    const start = Date.now();
    while (!(window.google && window.google.maps && window.google.maps.importLibrary)) {
      if (Date.now() - start > timeoutMs) return false;
      await new Promise((r) => setTimeout(r, 120));
    }
    return true;
  }

  window.saranaMapsAutocomplete = async function (query) {
    try {
      if (!query || query.trim().length < 2) return JSON.stringify([]);
      const ready = await ensureGoogleReady(2500);
      if (!ready) return JSON.stringify([]);

      const { AutocompleteSessionToken, AutocompleteSuggestion } =
        await google.maps.importLibrary("places");

      if (!sessionToken) {
        sessionToken = new AutocompleteSessionToken();
      }

      const response = await AutocompleteSuggestion.fetchAutocompleteSuggestions({
        input: query.trim(),
        includedRegionCodes: ["id"],
        language: "id",
        sessionToken: sessionToken,
      });

      const items = [];
      for (const s of response.suggestions || []) {
        const pred = s.placePrediction;
        if (!pred) continue;
        const id = pred.placeId || String(Math.random());
        predictionCache.set(id, pred);
        items.push({
          placeId: id,
          description: pred.text ? pred.text.text : "",
        });
      }
      return JSON.stringify(items.slice(0, 5));
    } catch (e) {
      console.warn("saranaMapsAutocomplete error:", e);
      return JSON.stringify([]);
    }
  };

  window.saranaMapsPlaceDetails = async function (placeId) {
    try {
      const ready = await ensureGoogleReady(2500);
      if (!ready) return JSON.stringify(null);

      const pred = predictionCache.get(placeId);
      if (!pred) return JSON.stringify(null);

      const place = pred.toPlace();
      await place.fetchFields({
        fields: ["displayName", "formattedAddress", "location"],
      });

      sessionToken = null;

      const loc = place.location;
      if (!loc) return JSON.stringify(null);
      return JSON.stringify({
        address: place.formattedAddress || place.displayName || "",
        lat: typeof loc.lat === "function" ? loc.lat() : loc.lat,
        lng: typeof loc.lng === "function" ? loc.lng() : loc.lng,
      });
    } catch (e) {
      console.warn("saranaMapsPlaceDetails error:", e);
      return JSON.stringify(null);
    }
  };

  async function fetchOsrmEndpoint(baseUrl, coords) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 5000);
    try {
      const url = `${baseUrl}/${coords}?overview=simplified&geometries=geojson`;
      const res = await fetch(url, { signal: controller.signal });
      if (!res.ok) return null;
      const json = await res.json();
      if (!json.routes || json.routes.length === 0) return null;

      const r = json.routes[0];
      const pathPoints = (r.geometry?.coordinates || []).map((c) => [c[1], c[0]]);
      if (pathPoints.length < 2) return null;
      return {
        distanceMeters: Math.round(r.distance || 0),
        durationMillis: Math.round((r.duration || 0) * 1000),
        path: pathPoints,
      };
    } catch (_) {
      return null;
    } finally {
      clearTimeout(timer);
    }
  }

  async function computeRoadFallback(payload) {
    const coords = [
      `${payload.originLng},${payload.originLat}`,
      ...(payload.stops || []).map((s) => `${s.lng},${s.lat}`),
      `${payload.destLng},${payload.destLat}`,
    ].join(";");

    const primary = await fetchOsrmEndpoint(
      "https://router.project-osrm.org/route/v1/driving",
      coords
    );
    if (primary) return primary;

    return await fetchOsrmEndpoint(
      "https://routing.openstreetmap.de/routed-car/route/v1/driving",
      coords
    );
  }

  window.saranaMapsComputeRoute = async function (payloadJson) {
    let payload;
    try {
      payload = JSON.parse(payloadJson);
    } catch (_) {
      return JSON.stringify(null);
    }

    // 1. Primary: Google Maps JS Routes API with strict timeout
    try {
      const ready = await ensureGoogleReady(1500);
      if (ready) {
        const { Route } = await withTimeout(
          google.maps.importLibrary("routes"),
          2500
        );
        const req = {
          origin: { lat: payload.originLat, lng: payload.originLng },
          destination: { lat: payload.destLat, lng: payload.destLng },
          travelMode: "DRIVING",
          fields: ["path", "distanceMeters", "durationMillis"],
        };

        if (Array.isArray(payload.stops) && payload.stops.length > 0) {
          req.intermediates = payload.stops.map((s) => ({
            location: { lat: s.lat, lng: s.lng },
          }));
        }

        const { routes } = await withTimeout(Route.computeRoutes(req), 3500);
        if (routes && routes.length > 0 && routes[0].path && routes[0].path.length > 1) {
          const route = routes[0];
          const pathPoints = route.path.map((pt) => [
            typeof pt.lat === "function" ? pt.lat() : pt.lat,
            typeof pt.lng === "function" ? pt.lng() : pt.lng,
          ]);
          return JSON.stringify({
            distanceMeters: route.distanceMeters || 0,
            durationMillis: route.durationMillis || 0,
            path: pathPoints,
          });
        }
      }
    } catch (e) {
      console.warn("Google Route.computeRoutes fallback triggered:", e);
    }

    // 2. Fast dual road-following fallback (OSRM + OpenStreetMap DE)
    const fallback = await computeRoadFallback(payload);
    return JSON.stringify(fallback);
  };
})();
