import 'package:flutter/material.dart';
class Mytxt extends StatelessWidget{
    final String title;
    final Color color;
    final double size;
    final AlignmentGeometry alignment;
    const Mytxt({
      super.key,
      required this.title,
      required this.color,
      required this.size,
      required this.alignment
    });
    @override
    Widget build(BuildContext context){
      return Padding(
        padding:EdgeInsets.only(left: 8.0,right: 8.0,top: 6.0,bottom: 4.0),
        child: Align(
          alignment: alignment,
          child: Text(title,
            style: TextStyle(
              color: color,
              fontSize:size
            ),
          
          
          ),
        ),
        
        );


    }



}