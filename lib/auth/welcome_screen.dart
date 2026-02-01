import 'package:deek/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:deek/auth/signup_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: Column(
            
              children: [
                    SizedBox(height:height*0.30),
                    SizedBox(
                      //width: 200,
                      height: 80,
                      child: Image.asset('assets/logo.png'),
                    ),
            
                SizedBox(height: height * 0.015),
                const Text(
                  'Your City, Decoded!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
            
                SizedBox(height: height * 0.17),
                Align(
                  alignment: Alignment.centerLeft,
            
                child: Text(
                  'Know the Way,\nPay the Right Price',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height:1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ),
                SizedBox(height: height * 0.03),
                SizedBox(
                  width: double.infinity,
                  height: height*0.06,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SignupScreen()),
                      );
                    },
                    child: const Text('Create an account',
                    style: TextStyle(
                      color: Colors.white
                    ),
                    ),
            
                  ),
                ),
            
                SizedBox(height: height * 0.01),
            
                SizedBox(
                  width: double.infinity,
                  height: height*0.06,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => LoginScreen()),
                        );
                      },
            
                    child: const Text(
                      'I already have an account',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}