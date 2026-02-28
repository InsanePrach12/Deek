import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/converters.dart';

class SupabaseService {
  final SupabaseClient db = Supabase.instance.client;

  Future<int?> findMainId(String name) async {
    final res = await db
        .from('location_v')
        .select('id')
        .ilike('name', '%$name%')
        .eq('sub_id', 0)
        .limit(1);

    final list = res as List;
    if (list.isEmpty) return null;
    return asInt(list.first['id']);
  }

  /// Search location names from location_v for autocomplete suggestions.
  /// Only returns main locations (sub_id = 0) and limits to [limit] results.
  Future<List<String>> searchLocations(String query, {int limit = 6}) async {
    if (query.trim().isEmpty) return [];

    final res = await db
        .from('location_v')
        .select('name')
        .ilike('name', '%$query%')
        .eq('sub_id', 0)
        .limit(limit);

    final list = res as List;
    return list
        .map((row) => row['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<List<Map<String, dynamic>>> loadRoutesMainGraph() async {
    final res = await db
        .from('Route')
        .select('starting_id,destination_id,fare');
    return List<Map<String, dynamic>>.from(res as List);
  }

  Future<Map<String, dynamic>?> findRouteRowEitherWay(int aId, int bId) async {
    final forward = await db
        .from('Route')
        .select('starting_id,starting_sub,destination_id,destination_sub,fare')
        .eq('starting_id', aId)
        .eq('destination_id', bId)
        .limit(1);

    final fList = forward as List;
    if (fList.isNotEmpty) return Map<String, dynamic>.from(fList.first as Map);

    final reverse = await db
        .from('Route')
        .select('starting_id,starting_sub,destination_id,destination_sub,fare')
        .eq('starting_id', bId)
        .eq('destination_id', aId)
        .limit(1);

    final rList = reverse as List;
    if (rList.isNotEmpty) return Map<String, dynamic>.from(rList.first as Map);

    return null;
  }

  Future<LatLng?> getPoint(int id, int sub) async {
    final res = await db
        .from('location_v')
        .select('lat,lng')
        .eq('id', id)
        .eq('sub_id', sub)
        .limit(1);

    final list = res as List;
    if (list.isEmpty) return null;

    final row = list.first;
    if (row['lat'] == null || row['lng'] == null) return null;

    return LatLng(asDouble(row['lat']), asDouble(row['lng']));
  }

  /// Return the display name for a location given its id/sub.
  ///
  /// Used in UI to label segments of the route.
  Future<String?> getLocationName(int id, int sub) async {
    final res = await db
        .from('location_v')
        .select('name')
        .eq('id', id)
        .eq('sub_id', sub)
        .limit(1);

    final list = res as List;
    if (list.isEmpty) return null;
    return list.first['name'] as String?;
  }
}