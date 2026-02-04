import'package:flutter/material.dart';
class Myelevatedbutton extends StatelessWidget{
  final VoidCallback onPressed;
  final String title;
  final Color color;

  const Myelevatedbutton({
          super.key,
          required this.title,
          required this.onPressed,
          required this.color  
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 9.0,right: 9.0),
      child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor:color,
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child:Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
    );
  }
}