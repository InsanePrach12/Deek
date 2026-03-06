import 'package:deek/search/mycontainer.dart';
import 'package:flutter/material.dart';
class SearchPage extends StatelessWidget {
  final TextEditingController currentlocation = TextEditingController();
  final TextEditingController destination = TextEditingController();
  
  SearchPage({ super.key});

  @override
  Widget build(BuildContext context) {
    final findRoute = ModalRoute.of(context)!.settings.arguments as Function;
    return Scaffold(
      backgroundColor:const Color(0xFF0F172A) ,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: MyContainer(currentlocation: currentlocation, destination: destination,
           onPressed: (){
          findRoute(currentlocation, destination);
           Navigator.pop(context);},),
        ),
      ),
      );
  }
}