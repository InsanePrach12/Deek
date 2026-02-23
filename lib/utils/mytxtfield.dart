import 'package:flutter/material.dart';
class mytextfield extends StatelessWidget{
  final controller;
  final String hintText;
  final bool obscuretext;
  final bool enabled;
  const mytextfield({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscuretext,
    required this.enabled,
    });
  @override
  Widget build(BuildContext context){
    return Padding(
          padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 2.0,bottom: 2.0),
          child: TextField(
            controller: controller,
            obscureText:obscuretext,
            style: const TextStyle(
                  color: Colors.white,
                ),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              fillColor: Color(0xFF1e293b),
              filled: enabled,
              hintText: hintText,
                  ),
                ),
              );
    
  }
}