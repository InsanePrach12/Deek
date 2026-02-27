import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Small reusable search field widget used on the home screen.
class SearchBar extends StatelessWidget {
  final VoidCallback onTap;

  const SearchBar({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: SizedBox(
        height: 50,
        width: double.infinity,
        child: GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            child: CupertinoSearchTextField(
              placeholder: "Enter your location Location",
              placeholderStyle: const TextStyle(color: Colors.white70),
              style: const TextStyle(color: Colors.white70),
              backgroundColor: const Color(0xFF1e293b),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: const Icon(Icons.close, color: Colors.white70),
            ),
          ),
        ),
      ),
    );
  }
}
