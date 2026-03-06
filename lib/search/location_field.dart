import 'package:deek/services/supabase_service.dart';
import 'package:deek/search/suggestion_list.dart';
import 'package:flutter/material.dart';

/// A self-contained text field that fetches location name suggestions
/// from Supabase as the user types and shows them in a dropdown overlay.
class LocationField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;

  const LocationField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
  });

  @override
  State<LocationField> createState() => _LocationFieldState();
}

class _LocationFieldState extends State<LocationField> {
  final SupabaseService _supabase = SupabaseService();
  final FocusNode _focus = FocusNode();
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _focus.addListener(() {
      if (!_focus.hasFocus) setState(() => _suggestions = []);
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focus.dispose();
    super.dispose();
  }

  Future<void> _onTextChanged() async {
    final query = widget.controller.text.trim();
    if (query.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    final results = await _supabase.searchLocations(query);
    if (mounted && _focus.hasFocus) setState(() => _suggestions = results);
  }

  void _onSelect(String name) {
    widget.controller.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    setState(() => _suggestions = []);
    _focus.unfocus();
  }

  void _clearField() {
    widget.controller.clear();
    setState(() => _suggestions = []);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(widget.icon, color: Colors.white),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: const TextStyle(color: Color(0xFFB0B8C4)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  fillColor: const Color(0xFF1E293B),
                  filled: true,
                  suffixIcon: widget.controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear,
                              color: Color(0xFF94A3B8), size: 18),
                          onPressed: _clearField,
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
        if (_suggestions.isNotEmpty)
          SuggestionList(suggestions: _suggestions, onSelect: _onSelect),
      ],
    );
  }
}