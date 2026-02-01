import 'package:deek/auth/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:deek/home_screen.dart';
import 'package:deek/services/auth_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final authPage=AuthPage();
  void login() async{
    final email = emailController.text;
    final password = passwordController.text;
    try{
      await authPage.signInWithPasswordAndEmail(email, password);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
            SnackBar(content: Text("Login successful!"),));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>HomeScreen()));

      }
    }catch(e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(("Error $e"))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body:SafeArea(
        child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                  children:[
                    Image.asset(
                      'assets/logo.png',
                      height: height*0.35,
                    ),
                    SizedBox(height: height * 0.01),
            Align(
                alignment: Alignment.centerLeft,
              child: Text(
                'Login to your account',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
                    SizedBox(height: height * 0.01),
                    TextField(
                      controller: emailController,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    TextField(
                      controller: passwordController,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      cursorColor: Colors.white,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.02),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    ElevatedButton(
                      onPressed: login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A73E8),
                        minimumSize: const Size(double.infinity, 35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Log in',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    const Text(
                      'Or sign in with',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                      ),
                    ),
                SizedBox(height: height * 0.08),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                    const Text(
                      "don’t have an account? ",
                       style: TextStyle(color: Colors.white60),
                    ),
                     TextButton(
                       onPressed: () {
                         Navigator.push(
                           context,
                           MaterialPageRoute(builder: (context) => SignupScreen()),
                         );
                       },
                    child:const Text(
                      'Signup !',
                      style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                  ),
                ),
        ),
                  ]
              ),
         ],
              ),

        ),
      ),
    );
  }
}



