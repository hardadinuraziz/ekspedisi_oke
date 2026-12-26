// Modern Google Maps JS API bridge for Flutter Web:
// - Places API (New): AutocompleteSuggestion + Place.fetchFields
// - Routes API (JS): Route.computeRoutes (real road polylines, distanceMeters, durationMillis)
//   with OSRM road-routing fallback if demo key quota/restriction blocks Routes API.
(function () {
  let sessionToken = null;
  const predictionCache = new Map();

  async function ensureGoogleReady(timeoutMs = 8000) {
    const start = Date.now();
    while (!(window.google && window.google.maps && window.google.maps.importLibrary)) {
      if (Date.now() - start > timeoutMs) return false;
      await new Promise((r) => setTimeout(r, 150));
    }
    return true;
  }

  window.saranaMapsAutocomplete = async function (query) {
    try {
      if (!query || query.trim().length < 2) return JSON.stringify([]);
      const ready = await ensureGoogleReady();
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
      const ready = await ensureGoogleReady();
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

  async function computeOsrmFallback(payload) {
    try {
      const coords = [
        `${payload.originLng},${payload.originLat}`,
        ...(payload.stops || []).map((s) => `${s.lng},${s.lat}`),
        `${payload.destLng},${payload.destLat}`,
      ].join(";");

      const url = `https://router.project-osrm.org/route/v1/driving/${coords}?overview=full&geometries=geojson`;
      const res = await fetch(url);
      if (!res.ok) return null;
      const json = await res.json();
      if (!json.routes || json.routes.length === 0) return null;

      const r = json.routes[0];
      const pathPoints = (r.geometry?.coordinates || []).map((c) => [c[1], c[0]]);
      return {
        distanceMeters: Math.round(r.distance || 0),
        durationMillis: Math.round((r.duration || 0) * 1000),
        path: pathPoints,
      };
    } catch (e) {
      console.warn("OSRM fallback error:", e);
      return null;
    }
  }

  window.saranaMapsComputeRoute = async function (payloadJson) {
    let payload;
    try {
      payload = JSON.parse(payloadJson);
    } catch (_) {
      return JSON.stringify(null);
    }

    // 1. Primary: Google Maps JS Routes API (Route.computeRoutes)
    try {
      const ready = await ensureGoogleReady(6000);
      if (ready) {
        const { Route } = await google.maps.importLibrary("routes");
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

        const { routes } = await Route.computeRoutes(req);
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

    // 2. Fallback: Real road-following routing via OSRM
    const fallback = await computeOsrmFallback(payload);
    return JSON.stringify(fallback);
  };
})();
