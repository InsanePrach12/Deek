import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'services/supabase_service.dart';
import 'services/routing_service.dart';
import 'utils/map_utils.dart';
import 'utils/algorithms.dart';

import 'home/widgets/search_bar.dart' as home_widgets;
import 'home/widgets/zoom_controls.dart';
import 'home/widgets/route_breakdown_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Map / routing state
  final SupabaseService _supabaseService = SupabaseService();
  final RoutingService _routingService = RoutingService();

  final mapController = MapController();
  List<Polyline> polylines = <Polyline>[];
  List<Marker> markers = <Marker>[];
  int? totalFare;
  // store the most recent segment list so the fare pill can re‑show breakdown
  List<Map<String, dynamic>>? _lastSegments;
  bool loading = false;
  double _zoom = 12;
  int _selectedIndex = 0;

  final List<Color> _segColors = const [
    Colors.greenAccent,
    Colors.orangeAccent,
    Colors.cyanAccent,
    Colors.purpleAccent,
    Colors.yellowAccent,
    Colors.pinkAccent,
    Colors.lightBlueAccent,
  ];

  void snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> findMinimumFareRoute(
    TextEditingController currentlocation,
    TextEditingController destination,
  ) async {
    final startName = currentlocation.text.trim();
    final destName = destination.text.trim();

    if (startName.isEmpty || destName.isEmpty) {
      snack("Enter start and destination.");
      return;
    }

    setState(() {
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

      // collect data for bottom-sheet UI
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
            createDashedLine(
              lastArrivalPoint,
              startExact,
              color: Colors.white70,
            ),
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
          // first point in the journey
          newMarkers.add(
            buildCustomMarker(startExact, Colors.blueAccent, "START"),
          );
          segments.add({'type': 'start', 'name': startNameExact});
        }

        final segColor = _segColors[segIndex % _segColors.length];
        segIndex++;

        final roadPts = await _routingService.fetchOSRM(startExact, destExact);
        newPolys.add(
          Polyline(points: roadPts, strokeWidth: 5, color: segColor),
        );
        boundsPts.addAll(roadPts);

        if (i > 0) {
          newMarkers.add(
            buildCustomMarker(startExact, segColor, "TAKE ${i + 1}"),
          );
        }
        newMarkers.add(
          buildCustomMarker(destExact, segColor, "LEAVE ${i + 1}"),
        );

        segments.add({
          'type': 'ride',
          'toName': destNameExact,
          'fare': (row['fare'] as num).toInt(),
        });

        lastArrivalPoint = destExact;
      }

      // The analyzer thinks this can never be null here, but the check is
      // semantically correct when the path has zero hops.  Leave it in for
      // clarity and silence the lint.
      if (lastArrivalPoint != null) {
        // ignore: unnecessary_null_comparison
        newMarkers.add(
          buildCustomMarker(lastArrivalPoint, Colors.redAccent, "END"),
        );
        if (lastSegmentName != null) {
          segments.add({'type': 'end', 'name': lastSegmentName});
        }
      }

      // cost comes directly from the dijkstra calculation above.  In the
      // rare event that the cost computed by summing the individual segment
      // fares differs, we'll still display the algorithm value but log both
      // for debugging.
      final segmentSum = segments
          .where((e) => e['type'] == 'ride')
          .fold<int>(0, (p, e) => p + (e['fare'] as int));
      if (segmentSum != cost) {
        // ignore: avoid_print
        print(
          'WARNING: algorithm cost $cost does not match segment sum $segmentSum',
        );
      }

      _lastSegments = List<Map<String, dynamic>>.from(segments);

      setState(() {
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

      // show results in bottom sheet
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        RouteBreakdownSheet.show(context, segments, cost);
      }
    } finally {
      setState(() => loading = false);
    }
  }

  void _zoomIn() {
    _zoom = min(_zoom + 1, 19);
    final c = mapController.camera.center;
    mapController.move(c, _zoom);
    setState(() {});
  }

  void _zoomOut() {
    _zoom = max(_zoom - 1, 2);
    final c = mapController.camera.center;
    mapController.move(c, _zoom);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          _buildMap(),
          SafeArea(
            child: Column(
              children: [
                home_widgets.SearchBar(
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/Search',
                    arguments: findMinimumFareRoute,
                  ),
                ),
              ],
            ),
          ),
          ZoomControls(
            onZoomIn: _zoomIn,
            onZoomOut: _zoomOut,
            showBelowFare: false, // fare shown as small floating pill
          ),
          if (totalFare != null) _buildFareBar(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildMap() => FlutterMap(
    mapController: mapController,
    options: MapOptions(
      initialCenter: const LatLng(24.8949, 91.8687),
      initialZoom: _zoom,
      onPositionChanged: (pos, _) {
        if (pos.zoom != null) _zoom = pos.zoom!;
      },
    ),
    children: [
      TileLayer(
        urlTemplate:
            'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
        subdomains: const ['a', 'b', 'c', 'd'],
        userAgentPackageName: 'com.example.deek',
      ),
      PolylineLayer(polylines: polylines),
      MarkerLayer(markers: markers),
    ],
  );

  Widget _buildFareBar() {
    if (totalFare == null || _lastSegments == null)
      return const SizedBox.shrink();

    // Calculate transfer count: number of ride segments minus 1
    final transfers =
        (_lastSegments!.where((e) => e['type'] == 'ride').length - 1).clamp(
          0,
          999,
        );

    return Positioned(
      left: 16,
      bottom: 16,
      child: GestureDetector(
        onTap: () {
          RouteBreakdownSheet.show(context, _lastSegments!, totalFare!);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF273049),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Cost with Taka icon
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.currency_exchange,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '৳$totalFare',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              // Transfer count with car icon
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_taxi, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '$transfers',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() => BottomNavigationBar(
    backgroundColor: const Color.fromARGB(255, 12, 15, 23),
    selectedItemColor: Colors.white,
    unselectedItemColor: Colors.grey,
    currentIndex: _selectedIndex,
    onTap: (index) {
      setState(() => _selectedIndex = index);
      if (index == 0) {
        Navigator.pushNamed(context, '/Home');
      } else if (index == 1) {
        Navigator.pushNamed(context, '/Profile');
      }
    },
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
    ],
  );
}
