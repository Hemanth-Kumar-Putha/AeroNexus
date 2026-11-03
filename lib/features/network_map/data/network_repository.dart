import 'package:dio/dio.dart';
import '../domain/network_models.dart';

/// The only thing the UI knows about. Today it is the REST API; later it
/// can be a live feed from a real airline, and no screen has to change.
abstract class NetworkRepository {
  Future<NetworkData> fetchNetwork();
}

class ApiNetworkRepository implements NetworkRepository {
  ApiNetworkRepository(this._dio);
  final Dio _dio;

  @override
  Future<NetworkData> fetchNetwork() async {
    final res = await _dio.get<Map<String, dynamic>>('/api/v1/network');
    return NetworkData.fromJson(res.data!);
  }
}

/// Used only when the backend is not running, so front-end work never blocks.
class SampleNetwork {
  static const data = NetworkData(
    airlineName: 'SkyLink Airways',
    isSample: true,
    airports: [
      Airport(iata: 'HYD', name: 'Rajiv Gandhi International', city: 'Hyderabad', lat: 17.2403, lon: 78.4294, role: AirportRole.hub),
      Airport(iata: 'DEL', name: 'Indira Gandhi International', city: 'Delhi', lat: 28.5562, lon: 77.1000, role: AirportRole.hub),
      Airport(iata: 'BOM', name: 'Chhatrapati Shivaji Maharaj International', city: 'Mumbai', lat: 19.0896, lon: 72.8656, role: AirportRole.spoke),
      Airport(iata: 'BLR', name: 'Kempegowda International', city: 'Bengaluru', lat: 13.1986, lon: 77.7066, role: AirportRole.spoke),
      Airport(iata: 'MAA', name: 'Chennai International', city: 'Chennai', lat: 12.9900, lon: 80.1693, role: AirportRole.spoke),
      Airport(iata: 'CCU', name: 'Netaji Subhas Chandra Bose International', city: 'Kolkata', lat: 22.6547, lon: 88.4467, role: AirportRole.spoke),
      Airport(iata: 'COK', name: 'Cochin International', city: 'Kochi', lat: 10.1520, lon: 76.4019, role: AirportRole.spoke),
    ],
    routes: [
      FlightRoute(origin: 'DEL', destination: 'HYD', kind: RouteKind.hubSpoke, distanceKm: 1250),
      FlightRoute(origin: 'BOM', destination: 'HYD', kind: RouteKind.hubSpoke, distanceKm: 620),
      FlightRoute(origin: 'BLR', destination: 'HYD', kind: RouteKind.hubSpoke, distanceKm: 500),
      FlightRoute(origin: 'CCU', destination: 'DEL', kind: RouteKind.hubSpoke, distanceKm: 1310),
      FlightRoute(origin: 'BLR', destination: 'BOM', kind: RouteKind.p2p, distanceKm: 840),
      FlightRoute(origin: 'COK', destination: 'MAA', kind: RouteKind.p2p, distanceKm: 540),
    ],
  );
}
