import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  /// Fetches a road-following route from OSRM between two LatLng points.
  Future<List<LatLng>> fetchOSRM(LatLng a, LatLng b) async {
    final url =
        "https://router.project-osrm.org/route/v1/driving/"
        "${a.longitude},${a.latitude};${b.longitude},${b.latitude}"
        "?overview=full&geometries=geojson";

    try {
      final resp = await http.get(Uri.parse(url));
      if (resp.statusCode != 200) return [a, b];

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final routes = data['routes'];
      if (routes is! List || routes.isEmpty) return [a, b];

      final geom = routes[0]['geometry'] as Map<String, dynamic>;
      final coords = geom['coordinates'] as List;

      return coords
          .map<LatLng>(
            (c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
          )
          .toList();
    } catch (_) {
      return [a, b]; // Fallback to straight line
    }
  }
}
