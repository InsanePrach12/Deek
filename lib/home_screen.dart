import 'dart:math';
import 'package:deek/utils/mycontainer.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'services/supabase_service.dart';
import 'services/routing_service.dart';
import 'utils/map_utils.dart';
import 'utils/algorithms.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController currentlocation = TextEditingController();
  final TextEditingController destination = TextEditingController();
  // Map / routing state
  final SupabaseService _supabaseService = SupabaseService();
  final RoutingService _routingService = RoutingService();

  final mapController = MapController();
  List<Polyline> polylines = <Polyline>[];
  List<Marker> markers = <Marker>[];
  int? totalFare;
  bool loading = false;
  double _zoom = 12;

  final List<Color> _segColors = const [
    Colors.greenAccent,
    Colors.orangeAccent,
    Colors.cyanAccent,
    Colors.purpleAccent,
    Colors.yellowAccent,
    Colors.pinkAccent,
    Colors.lightBlueAccent,
  ];
  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      Navigator.pushReplacementNamed(context, '/Login');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error signing out: $error')));
      }
    }
  }

  void snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> findMinimumFareRoute() async {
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

      LatLng? lastArrivalPoint;
      int segIndex = 0;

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

        if (startExact == null || destExact == null) {
          snack("Missing location points for $aId or $bId");
          return;
        }

        if (lastArrivalPoint != null && lastArrivalPoint != startExact) {
          newPolys.addAll(
            createDashedLine(
              lastArrivalPoint,
              startExact,
              color: Colors.white70,
            ),
          );
          boundsPts.add(lastArrivalPoint);
          boundsPts.add(startExact);
        } else if (lastArrivalPoint == null) {
          newMarkers.add(
            buildCustomMarker(startExact, Colors.blueAccent, "START"),
          );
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

        lastArrivalPoint = destExact;
      }

      if (lastArrivalPoint != null) {
        newMarkers.add(
          buildCustomMarker(lastArrivalPoint, Colors.redAccent, "END"),
        );
      }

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

      snack("Main path: ${path.join(" → ")} | Fare: $cost");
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: signOut,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sign Out'),
            ),
          ),
          GestureDetector(
            onTap: () {
              // Navigate to profile screen
              Navigator.pushNamed(context, '/Profile');
            },
            child: Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.only(right: 16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.person, color: Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map in background with dark tiles
          FlutterMap(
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
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // MyContainer provides the two text controllers
                  MyContainer(
                    currentlocation: currentlocation,
                    destination: destination,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : findMinimumFareRoute,
                      child: Text(loading ? 'Finding...' : 'Find minimum fare'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Original welcome content
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          SizedBox(height: 20),
                          Text(
                            "Welcome to Deek!",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Zoom controls
          Positioned(
            right: 12,
            bottom: totalFare != null ? 100 : 40,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'zoom_in',
                  mini: true,
                  onPressed: _zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'zoom_out',
                  mini: true,
                  onPressed: _zoomOut,
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          // Bottom fare bar
          if (totalFare != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.black.withOpacity(0.85),
                child: Text(
                  'Total Fare: $totalFare',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
