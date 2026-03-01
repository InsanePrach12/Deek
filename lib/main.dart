import 'package:deek/auth/auth/login_screen.dart';
import 'package:deek/auth/auth/signup_screen.dart';
import 'package:deek/profile_screen.dart';
import 'package:deek/search/searchpage.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:deek/services/auth_gate.dart';

void main() async{
  await Supabase.initialize(
    url:'https://ombpbujzbommuavtoczf.supabase.co',
      anonKey:'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9tYnBidWp6Ym9tbXVhdnRvY3pmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk2Njc4OTUsImV4cCI6MjA4NTI0Mzg5NX0.A1nI0M2BWzdGzixlMEESUDwe9xz5S5H130mvdiik0pk',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Deek",
      home: AuthGate(),
      routes: {
        '/Signup': (context)=> SignupScreen(),
        '/Login':(context)=>LoginScreen(),
        '/Profile':(context)=>ProfileScreen(),
        '/HomeScreen':(context)=>AuthGate(),
        '/Search':(context)=>SearchPage(),
      },
    );
  }
}
