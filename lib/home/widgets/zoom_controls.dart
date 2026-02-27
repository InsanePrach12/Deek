import 'package:flutter/material.dart';

/// Floating zoom buttons, positioned over the map.
class ZoomControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final bool showBelowFare;

  const ZoomControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.showBelowFare,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 12,
      bottom: showBelowFare ? 100 : 40,
      child: Column(
        children: [
          FloatingActionButton(
            heroTag: 'zoom_in',
            mini: true,
            onPressed: onZoomIn,
            backgroundColor: const Color.fromARGB(255, 18, 23, 32),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'zoom_out',
            mini: true,
            onPressed: onZoomOut,
            backgroundColor: const Color.fromARGB(255, 18, 23, 32),
            child: const Icon(Icons.remove, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
