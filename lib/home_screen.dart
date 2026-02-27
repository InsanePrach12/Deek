import 'dart:math';
import 'package:deek/utils/mycontainer.dart';
import 'package:flutter/cupertino.dart';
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
  // Map / routing state
  final SupabaseService _supabaseService = SupabaseService();
  final RoutingService _routingService = RoutingService();

  final mapController = MapController();
  List<Polyline> polylines = <Polyline>[];
  List<Marker> markers = <Marker>[];
  int? totalFare;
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

  Future<void> findMinimumFareRoute(currentlocation, destination) async {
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

      // show results in a draggable bottom sheet instead of a snackbar
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) {
            return GestureDetector(
              onTap: () => Navigator.pop(ctx),// absorb taps inside
              child: DraggableScrollableSheet(
                // start at 40% of the screen height
                initialChildSize: 0.4,
                // prevent collapsing below 40% so it remains visible until dismissed
                minChildSize: 0.4,
                maxChildSize: 0.8,
                builder: (context, scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: ListView(
                      controller: scrollController,
                      children: [
                        ListTile(
                          leading: const Icon(
                              Icons.route_outlined, // Changed from Icons.route
                              color: Colors.white,
                            ),
                          title: Text('Path: ${path.join(' → ')}',
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white)),
                        ),
                        ListTile(
                          leading: const Icon(Icons.attach_money,color: Colors.white70,),
                          title: Text('Fare: $cost',
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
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
              padding: const EdgeInsets.all(8),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/Search',
                            arguments: findMinimumFareRoute,
                          ),
                          child: AbsorbPointer(
                            child: CupertinoSearchTextField(
                              placeholder: "Enter your location Location",
                              placeholderStyle: const TextStyle(
                                color: Colors.white70,
                              ),
                              style: TextStyle(color: Colors.white70),
                              backgroundColor: Color(0xFF1e293b),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.white70,
                              ),
                              suffixIcon: Icon(
                                Icons.close,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
                  backgroundColor: Color.fromARGB(255, 18, 23, 32),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'zoom_out',
                  mini: true,
                  onPressed: _zoomOut,
                  backgroundColor: Color.fromARGB(255, 18, 23, 32),
                  child: const Icon(Icons.remove, color: Colors.white),
                ),
              ],
            ),
          ),

          // Bottom fare bar

        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color.fromARGB(255, 12, 15, 23),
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
      ),
    );
  }
}
