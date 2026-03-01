import 'package:deek/search/location_field.dart';
import 'package:deek/utils/myelevatedbutton.dart';
import 'package:flutter/material.dart';

class MyContainer extends StatelessWidget {
  final TextEditingController currentlocation;
  final TextEditingController destination;
  final VoidCallback onPressed;

  const MyContainer({
    super.key,
    required this.currentlocation,
    required this.destination,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LocationField(
              controller: currentlocation,
              hint: "Enter Your Current Location",
              icon: Icons.compass_calibration_outlined,
            ),
            const Divider(color: Color(0xFF334155), height: 1),
            LocationField(
              controller: destination,
              hint: "Enter Your Destination",
              icon: Icons.compare_arrows,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Opacity(
                    opacity: 0.8,
                    child: Myelevatedbutton(
                      title: 'Cheapest',
                      onPressed: onPressed,
                      color: const Color.fromARGB(255, 28, 36, 54),
                      left: 10,
                      right: 10,
                      size: 40,
                    ),
                  ),
                ),
                Expanded(
                  child: Opacity(
                    opacity: 0.8,
                    child: Myelevatedbutton(
                      title: 'Fastest',
                      onPressed: () {},
                      color: const Color.fromARGB(255, 28, 36, 54),
                      left: 10,
                      right: 10,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}