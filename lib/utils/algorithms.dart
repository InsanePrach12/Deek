import '../utils/converters.dart';

/// Implements graph algorithms for the Deek app.
class Algorithms {
  /// Dijkstra algorithm to find the minimum fare path between two main IDs.
  ///
  /// [start] - The ID of the starting location.
  /// [target] - The ID of the destination location.
  /// [routes] - A list of route maps containing 'starting_id', 'destination_id', and 'fare'.
  ///
  /// Returns a Map with 'path' (list of IDs) and 'cost' (total fare), or null if no path exists.
  static Map<String, dynamic>? dijkstraMain(
    int start,
    int target,
    List<Map<String, dynamic>> routes,
  ) {
    final graph = <int, List<Map<String, dynamic>>>{};

    for (final r in routes) {
      final u = asInt(r['starting_id']);
      final v = asInt(r['destination_id']);
      final cost = asInt(r['fare']);

      // Use directed edges since fare may differ by direction.  The path
      // reconstruction in `findMinimumFareRoute` already queries the route row
      // in the appropriate direction, so the algorithm must be consistent with
      // that behaviour.  Treating the graph as undirected sometimes allowed the
      // cheaper reverse-fare to be used, which produced a total cost that didn't
      // match the segment list shown to the user.
      graph.putIfAbsent(u, () => <Map<String, dynamic>>[]).add({
        'to': v,
        'cost': cost,
      });
    }

    if (!graph.containsKey(start) || !graph.containsKey(target)) return null;

    final dist = <int, int>{};
    final prev = <int, int?>{};
    final visited = <int>{};

    for (final node in graph.keys) {
      dist[node] = 1 << 30; // Infinity
      prev[node] = null;
    }
    dist[start] = 0;

    while (visited.length < graph.length) {
      int? u;
      int best = 1 << 30;

      for (final node in graph.keys) {
        final d = dist[node] ?? (1 << 30);
        if (!visited.contains(node) && d < best) {
          best = d;
          u = node;
        }
      }

      if (u == null || u == target) break;
      visited.add(u);

      for (final edge in graph[u] ?? []) {
        final v = edge['to'] as int;
        final cost = (edge['cost'] as num).toInt();
        final newDist = dist[u]! + cost;

        if (newDist < (dist[v] ?? (1 << 30))) {
          dist[v] = newDist;
          prev[v] = u;
        }
      }
    }

    if ((dist[target] ?? (1 << 30)) >= (1 << 30)) return null;

    final path = <int>[];
    int? cur = target;
    while (cur != null) {
      path.insert(0, cur);
      cur = prev[cur];
    }

    return {'path': path, 'cost': dist[target]!};
  }
}
