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
  double _opacity = 1.0;
  Offset? _pointerDownPosition;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (e) {
        _pointerDownPosition = e.position;
        _isDragging = false;
      },
      onPointerMove: (e) {
        if (_pointerDownPosition != null) {
          final distance = (e.position - _pointerDownPosition!).distance;
          if (distance > 10) {
            _isDragging = true;
          }
        }
      },
      onPointerUp: (e) async {
        if (!_isDragging) {
          await Future.delayed(const Duration(milliseconds: 150));
          if (mounted) setState(() => _opacity = _opacity == 1.0 ? 0 : 1.0);
        }
        _isDragging = false;
      },
      onPointerCancel: (e) {
        _isDragging = false;
      },
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: const Duration(milliseconds: 300),
        child: Container(
          height: 230,
          width: 400,
          margin: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: const Color(0xFF334155), width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 16.0,
              bottom: 0.0,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.compass_calibration_outlined, color: Colors.white),
                    Expanded(
                      child: Opacity(
                        opacity: 0.8,
                        child: mytextfield(
                          controller: widget.currentlocation,
                          hintText: 'Enter Your Current Location',
                          obscuretext: false,
                          enabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.compare_arrows, color: Colors.white),
                    Expanded(
                      child: Opacity(
                        opacity: 0.8,
                        child: mytextfield(
                          controller: widget.destination,
                          hintText: 'Enter Destination',
                          obscuretext: false,
                          enabled: false,
                        ),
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
        ),
      ),
    );
  }
}