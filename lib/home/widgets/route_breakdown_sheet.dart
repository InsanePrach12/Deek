import 'package:flutter/material.dart';

/// Utility for showing the route breakdown bottom sheet on home screen.
class RouteBreakdownSheet {
  static void show(
    BuildContext context,
    List<Map<String, dynamic>> segments,
    int cost,
  ) {
    Widget infoCard(String label, String value) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF273049),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final widgets = <Widget>[];

    widgets.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'ROUTE BREAKDOWN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Colors.white),
            ),
          ],
        ),
      ),
    );

    widgets.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            infoCard('TOTAL COST', '৳$cost'),
            const SizedBox(width: 8),
            infoCard(
              'TRANSFERS',
              ((segments.where((e) => e['type'] == 'ride').length - 1).clamp(
                0,
                999,
              )).toString(),
            ),
          ],
        ),
      ),
    );
    widgets.add(const SizedBox(height: 16));

    for (final seg in segments) {
      switch (seg['type'] as String) {
        case 'start':
          widgets.add(
            ListTile(
              leading: const Icon(Icons.location_on, color: Colors.greenAccent),
              title: const Text(
                'YOUR LOCATION',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                seg['name'] ?? '',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          );
          break;
        case 'ride':
          widgets.add(
            ListTile(
              leading: const Icon(Icons.local_taxi, color: Colors.blueAccent),
              title: Text(
                'CNG to ${seg['toName']}',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: Text(
                '৳${seg['fare']}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
          break;
        case 'walk':
          final dist = seg['distance'] as double;
          widgets.add(
            ListTile(
              leading: const Icon(Icons.directions_walk, color: Colors.grey),
              title: const Text(
                'TRANSFER POINT',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                'Walk ${dist.toStringAsFixed(1)} km',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          );
          break;
        case 'end':
          widgets.add(
            ListTile(
              leading: const Icon(Icons.flag, color: Colors.redAccent),
              title: const Text(
                'DESTINATION',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                seg['name'] ?? '',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          );
          break;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.4,
          maxChildSize: 0.8,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: ListView(controller: scrollController, children: widgets),
          ),
        ),
      ),
    );
  }
}
