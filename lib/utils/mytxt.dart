import 'package:flutter/material.dart';
class Mytxt extends StatelessWidget{
    final String title;
    const Mytxt({
      super.key,
      required this.title,
    });
    @override
    Widget build(BuildContext context){
      return Padding(
        padding:EdgeInsets.only(left: 8.0,right: 8.0,top: 4.0,bottom: 4.0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(title,
            style: TextStyle(
              color: Color.fromARGB(255, 92, 108, 131),
            ),
          
          
          ),
        ),
        
        );


    }



}