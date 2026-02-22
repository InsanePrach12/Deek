import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Generates a list of Polyline segments to create a dashed line effect between two points.
List<Polyline> createDashedLine(LatLng a, LatLng b, {
  required Color color,
  double strokeWidth = 3,
  int pieces = 28,
}) {
  final segs = <Polyline>[];
  for (int i = 0; i < pieces; i++) {
    if (i.isOdd) continue; // skip every other segment -> dashed effect
    final t1 = i / pieces;
    final t2 = (i + 1) / pieces;

    final p1 = LatLng(
      a.latitude + (b.latitude - a.latitude) * t1,
      a.longitude + (b.longitude - a.longitude) * t1,
    );
    final p2 = LatLng(
      a.latitude + (b.latitude - a.latitude) * t2,
      a.longitude + (b.longitude - a.longitude) * t2,
    );

    segs.add(Polyline(points: [p1, p2], strokeWidth: strokeWidth, color: color));
  }
  return segs;
}

/// Helper to build a custom marker with a location icon and a text label.
Marker buildCustomMarker(LatLng p, Color color, String label) {
  return Marker(
    point: p,
    width: 54,
    height: 54,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.location_on, size: 44, color: color),
        Positioned(
          top: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.75),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          ),
        ),
      ],
    ),
  );
}
