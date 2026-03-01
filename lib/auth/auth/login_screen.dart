import 'package:deek/auth/auth/signup_screen.dart';
import 'package:deek/utils/mytxt.dart';
import 'package:deek/utils/mytxtfield.dart';
import 'package:flutter/material.dart';
import 'package:deek/home/widgets/home_screen.dart';
import 'package:deek/services/auth_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final authPage = AuthPage();
  void login() async {
    final email = emailController.text;
    final password = passwordController.text;
    try {
      await authPage.signInWithPasswordAndEmail(email, password);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Login successful!")));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(("Error $e"))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              SizedBox(height: height * 0.15),
              SizedBox(
                //width: 200,
                height: 90,
                child: Image.asset('assets/logo.png'),
              ),
              SizedBox(height: height * 0.07),
              Mytxt(
                title: 'Login to your account',
                color: Colors.white,
                size: 18,
                alignment: Alignment.centerLeft,
              ),

              SizedBox(height: height * 0.01),
              Mytxt(
                title: "EMAIL",
                color: Color.fromARGB(255, 124, 139, 161),
                size: 14,
                alignment: Alignment.centerLeft,
              ),
              mytextfield(
                controller: emailController,
                hintText: 'Email',
                obscuretext: false,
                enabled: true,
              ),
              Mytxt(
                title: "PASSWORD",
                color: Color.fromARGB(255, 124, 139, 161),
                size: 14,
                alignment: Alignment.centerLeft,
              ),
              mytextfield(
                controller: passwordController,
                hintText: 'Password',
                obscuretext: true,
                enabled: true,
              ),
              SizedBox(height: height * 0.02),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(color: Colors.white, fontSize: 12),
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
                style: TextStyle(color: Colors.white, fontSize: 12),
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
                    child: const Text(
                      'Signup !',
                      style: TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
