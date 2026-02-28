import 'package:deek/home/widgets/route_breakdown_sheet.dart';
import 'package:deek/services/routing_service.dart';
import 'package:deek/services/supabase_service.dart';
import 'package:deek/utils/algorithms.dart';
import 'package:deek/utils/map_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class FindFare {
  final SupabaseService _supabaseService = SupabaseService();
  final RoutingService _routingService = RoutingService();

  // ── State owned by this class ──────────────────────────────────────────────
  List<Polyline> polylines = <Polyline>[];
  List<Marker> markers = <Marker>[];
  int? totalFare;
  List<Map<String, dynamic>>? lastSegments;
  bool loading = false;

  final List<Color> _segColors = const [
    Colors.greenAccent,
    Colors.orangeAccent,
    Colors.cyanAccent,
    Colors.purpleAccent,
    Colors.yellowAccent,
    Colors.pinkAccent,
    Colors.lightBlueAccent,
  ];

  // ── Main method ────────────────────────────────────────────────────────────
  /// [setStateCallback]  → the widget's setState so UI rebuilds happen correctly
  /// [context]           → needed for SnackBar + BottomSheet
  /// [mounted]           → guard against calling setState on disposed widget
  /// [mapController]     → passed in so the map can be re-fitted after routing
  Future<void> findMinimumFareRoute({
    required TextEditingController currentlocation,
    required TextEditingController destination,
    required void Function(void Function()) setStateCallback,
    required BuildContext context,
    required bool mounted,
    required MapController mapController,
  }) async {
    final startName = currentlocation.text.trim();
    final destName = destination.text.trim();

    void snack(String m) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }

    if (startName.isEmpty || destName.isEmpty) {
      snack("Enter start and destination.");
      return;
    }

    setStateCallback(() {
      loading = true;
      polylines = <Polyline>[];
      markers = <Marker>[];
      totalFare = null;
    });

    try {
      final startId = await _supabaseService.findMainId(startName);
      final destId = await _supabaseService.findMainId(destName);

      if (startId == null || destId == null) {
        snack("Location not found (check spelling).");
        return;
      }

      final routes = await _supabaseService.loadRoutesMainGraph();
      final dj = Algorithms.dijkstraMain(startId, destId, routes);

      if (dj == null) {
        snack("No path found.");
        return;
      }

      final path = List<int>.from(dj['path']);
      final cost = dj['cost'] as int;

      final newPolys = <Polyline>[];
      final newMarkers = <Marker>[];
      final boundsPts = <LatLng>[];
      final List<Map<String, dynamic>> segments = [];

      LatLng? lastArrivalPoint;
      int segIndex = 0;
      String? lastSegmentName;
      final Distance distanceCalc = const Distance();

      for (int i = 0; i < path.length - 1; i++) {
        final aId = path[i];
        final bId = path[i + 1];

        final row = await _supabaseService.findRouteRowEitherWay(aId, bId);
        if (row == null) {
          snack("Missing Route row for hop $aId → $bId");
          return;
        }

        final sId = (row['starting_id'] as num).toInt();
        final sSub = (row['starting_sub'] as num).toInt();
        final dId = (row['destination_id'] as num).toInt();
        final dSub = (row['destination_sub'] as num).toInt();

        final startExact = await _supabaseService.getPoint(sId, sSub);
        final destExact = await _supabaseService.getPoint(dId, dSub);
        final startNameExact =
            await _supabaseService.getLocationName(sId, sSub) ?? startName;
        final destNameExact =
            await _supabaseService.getLocationName(dId, dSub) ?? destName;

        if (startExact == null || destExact == null) {
          snack("Missing location points for $aId or $bId");
          return;
        }

        if (lastArrivalPoint != null && lastArrivalPoint != startExact) {
          // walking transfer between segments
          newPolys.addAll(
            createDashedLine(lastArrivalPoint, startExact, color: Colors.white70),
          );
          boundsPts.add(lastArrivalPoint);
          boundsPts.add(startExact);

          final walkDist = distanceCalc.as(
            LengthUnit.Kilometer,
            lastArrivalPoint,
            startExact,
          );
          segments.add({'type': 'walk', 'distance': walkDist});
        } else if (lastArrivalPoint == null) {
          newMarkers.add(buildCustomMarker(startExact, Colors.blueAccent, "START"));
          segments.add({'type': 'start', 'name': startNameExact});
        }

        final segColor = _segColors[segIndex % _segColors.length];
        segIndex++;

        final roadPts = await _routingService.fetchOSRM(startExact, destExact);
        newPolys.add(Polyline(points: roadPts, strokeWidth: 5, color: segColor));
        boundsPts.addAll(roadPts);

        if (i > 0) {
          newMarkers.add(buildCustomMarker(startExact, segColor, "TAKE ${i + 1}"));
        }
        newMarkers.add(buildCustomMarker(destExact, segColor, "LEAVE ${i + 1}"));

        segments.add({
          'type': 'ride',
          'toName': destNameExact,
          'fare': (row['fare'] as num).toInt(),
        });

        lastArrivalPoint = destExact;
      }

      if (lastArrivalPoint != null) {
        // ignore: unnecessary_null_comparison
        newMarkers.add(buildCustomMarker(lastArrivalPoint, Colors.redAccent, "END"));
        if (lastSegmentName != null) {
          segments.add({'type': 'end', 'name': lastSegmentName});
        }
      }

      final segmentSum = segments
          .where((e) => e['type'] == 'ride')
          .fold<int>(0, (p, e) => p + (e['fare'] as int));
      if (segmentSum != cost) {
        // ignore: avoid_print
        print('WARNING: algorithm cost $cost does not match segment sum $segmentSum');
      }

      lastSegments = List<Map<String, dynamic>>.from(segments);

      setStateCallback(() {
        totalFare = cost;
        polylines = newPolys;
        markers = newMarkers;
      });

      if (boundsPts.isNotEmpty) {
        mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(boundsPts),
            padding: const EdgeInsets.all(90),
          ),
        );
      }

      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        RouteBreakdownSheet.show(context, segments, cost);
      }
    } finally {
      setStateCallback(() => loading = false);
    }
  }
}