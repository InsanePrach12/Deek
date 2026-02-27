import 'package:deek/utils/myelevatedbutton.dart';
import 'package:deek/utils/mytxtfield.dart';
import 'package:flutter/material.dart';

class MyContainer extends StatefulWidget {
  final currentlocation;
  final destination;
  final VoidCallback onPressed;

  MyContainer({
    required this.currentlocation,
    required this.destination,
    required this.onPressed,
  });

  @override
  State<MyContainer> createState() => _MyContainerState();
}

class _MyContainerState extends State<MyContainer> {

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      width: 400,
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFF334155), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          top: 2.0,
          bottom: 0.0,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.compass_calibration_outlined, color: Colors.white),
                Expanded(
                  child: TextField(
                    controller: widget.currentlocation,
                    style: TextStyle(color: Colors.white),
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      hintText: "Enter Your Current Location",
                      hintStyle: TextStyle(color: const Color(0xFFB0B8C4)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Color(0xFF1e293b),
                      filled: true,
                    ),
                    obscureText: false,
                    enabled: true,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.compare_arrows, color: Colors.white),
                Expanded(
                  child: TextField(
                    controller: widget.destination,
                    style: TextStyle(color: Colors.white),
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      hintText: "Enter Your Destination",
                      hintStyle: TextStyle(color: const Color(0xFFB0B8C4)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Color(0xFF1e293b),
                      filled: true,
                    ),
                    obscureText: false,
                    enabled: true,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Opacity(
                    opacity: 0.8,
                    child: Myelevatedbutton(
                      title: 'Cheapest',
                      onPressed: widget.onPressed,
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
                      color: Color.fromARGB(255, 28, 36, 54),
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