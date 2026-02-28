import 'dart:math';
import 'package:deek/home/widgets/Findfare.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'home/widgets/search_bar.dart' as home_widgets;
import 'home/widgets/zoom_controls.dart';
import 'home/widgets/route_breakdown_sheet.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── All routing logic lives here now ──────────────────────────────────────
  final FindFare _findFare = FindFare();

  final mapController = MapController();
  double _zoom = 12;
  int _selectedIndex = 0;

  // ── Thin wrapper: forwards call to FindFare, passing the State helpers ─────
  Future<void> findMinimumFareRoute(
    TextEditingController currentlocation,
    TextEditingController destination,
  ) {
    return _findFare.findMinimumFareRoute(
      currentlocation: currentlocation,
      destination: destination,
      setStateCallback: setState,
      context: context,
      mounted: mounted,
      mapController: mapController,
    );
  }

  void _zoomIn() {
    _zoom = min(_zoom + 1, 19);
    mapController.move(mapController.camera.center, _zoom);
    setState(() {});
  }

  void _zoomOut() {
    _zoom = max(_zoom - 1, 2);
    mapController.move(mapController.camera.center, _zoom);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Read state from _findFare instead of local fields
    final totalFare = _findFare.totalFare;
    final lastSegments = _findFare.lastSegments;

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
            showBelowFare: false,
          ),
          if (totalFare != null && lastSegments != null)
            _buildFareBar(totalFare, lastSegments),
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
      PolylineLayer(polylines: _findFare.polylines),
      MarkerLayer(markers: _findFare.markers),
    ],
  );

  Widget _buildFareBar(int totalFare, List<Map<String, dynamic>> lastSegments) {
    final transfers =
        (lastSegments.where((e) => e['type'] == 'ride').length - 1).clamp(0, 999);

    return Positioned(
      left: 16,
      bottom: 16,
      child: GestureDetector(
        onTap: () => RouteBreakdownSheet.show(context, lastSegments, totalFare),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF273049),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.currency_exchange, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '৳$totalFare',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(width: 12),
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