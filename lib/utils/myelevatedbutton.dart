import'package:flutter/material.dart';
class Myelevatedbutton extends StatelessWidget{
  final VoidCallback onPressed;
  final String title;
  final Color color;
  final double left;
  final double right;
  final double size;

  const Myelevatedbutton({
          super.key,
          required this.title,
          required this.onPressed,
          required this.color,
          required this.left,
          required this.right,
          required this.size
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: left,right: right),
      child: SizedBox(
        child: ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:color,
                    minimumSize: Size(double.infinity, size),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child:Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
      ),
    );
  }
}