import 'dart:math' as math;

enum AirportRole { hub, spoke }

/// hubSpoke = flies through a hub. p2p = direct city pair, no hub involved.
enum RouteKind { hubSpoke, p2p }

class Airport {
  const Airport({
    required this.iata,
    required this.name,
    required this.city,
    required this.lat,
    required this.lon,
    required this.role,
  });

  final String iata, name, city;
  final double lat, lon;
  final AirportRole role;
  bool get isHub => role == AirportRole.hub;

  factory Airport.fromJson(Map<String, dynamic> j) => Airport(
        iata: j['iata'] as String,
        name: j['name'] as String,
        city: j['city'] as String,
        lat: (j['lat'] as num).toDouble(),
        lon: (j['lon'] as num).toDouble(),
        role: j['role'] == 'hub' ? AirportRole.hub : AirportRole.spoke,
      );
}

class FlightRoute {
  const FlightRoute({
    required this.origin,
    required this.destination,
    required this.kind,
    required this.distanceKm,
  });

  final String origin, destination;
  final RouteKind kind;
  final int distanceKm;

  bool touches(String iata) => origin == iata || destination == iata;

  factory FlightRoute.fromJson(Map<String, dynamic> j) => FlightRoute(
        origin: j['origin'] as String,
        destination: j['destination'] as String,
        kind: j['kind'] == 'p2p' ? RouteKind.p2p : RouteKind.hubSpoke,
        distanceKm: (j['distance_km'] as num).toInt(),
      );
}

class NetworkData {
  const NetworkData({
    required this.airlineName,
    required this.airports,
    required this.routes,
    this.isSample = false,
  });

  final String airlineName;
  final List<Airport> airports;
  final List<FlightRoute> routes;

  /// True when the API could not be reached and built-in sample data is shown.
  final bool isSample;

  List<Airport> get hubs => airports.where((a) => a.isHub).toList();

  Airport? airport(String iata) {
    for (final a in airports) {
      if (a.iata == iata) return a;
    }
    return null;
  }

  /// Width / height that keeps the map's proportions roughly true.
  double get mapAspect {
    if (airports.length < 2) return 1;
    final lats = airports.map((a) => a.lat), lons = airports.map((a) => a.lon);
    final latSpan = lats.reduce(math.max) - lats.reduce(math.min);
    final lonSpan = lons.reduce(math.max) - lons.reduce(math.min);
    if (latSpan == 0 || lonSpan == 0) return 1;
    final mid = (lats.reduce(math.max) + lats.reduce(math.min)) / 2;
    final ratio = lonSpan * math.cos(mid * math.pi / 180) / latSpan;
    return ratio.clamp(0.85, 1.7);
  }

  factory NetworkData.fromJson(Map<String, dynamic> j) => NetworkData(
        airlineName: (j['airline'] as Map<String, dynamic>)['name'] as String,
        airports: (j['airports'] as List)
            .map((e) => Airport.fromJson(e as Map<String, dynamic>))
            .toList(),
        routes: (j['routes'] as List)
            .map((e) => FlightRoute.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
