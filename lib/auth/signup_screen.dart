import 'package:deek/utils/mytxt.dart';
import 'package:deek/utils/mytxtfield.dart';
import 'package:flutter/material.dart';
import 'package:deek/services/auth_page.dart';
import 'package:deek/home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final authPage = AuthPage();
  void signUp()async {
    final email = emailController.text;
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(("Password don't match"),)));
      return;
    }

    try {
      await authPage.signUpWithPasswordAndEmail(email, password);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
            SnackBar(content: Text("Registration successful!"),));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>HomeScreen()));

      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
            SnackBar(content: Text("Error =$e"),));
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
              SizedBox(height: height*0.15,),
              SizedBox(
                //width: 200,
                height: 80,
                child: Image.asset('assets/logo.png'),
              ),
              SizedBox(height: height * 0.07),
              Padding(
                padding: EdgeInsetsGeometry.all(8.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Create your account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              Mytxt(title: "EMAIL"),
              mytextfield(controller: emailController, hintText: "Email", obscuretext: false),
               Mytxt(title: "PASSWORD"),
              mytextfield(controller:passwordController, hintText: "Password", obscuretext: true),
              Mytxt(title: "CONFIRM PASSWORD"),
              mytextfield(controller: confirmPasswordController, hintText: "Confirm Password", obscuretext: true),
              SizedBox(height: height * 0.02),
              ElevatedButton(
                onPressed: signUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A73E8),
                  minimumSize: const Size(double.infinity, 35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: height * 0.02),
              const Text(
                'Or sign up with',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: height * 0.08),
            ],
          ),

        ),
      ),
    );
  }
}





