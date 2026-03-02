import 'package:deek/utils/myelevatedbutton.dart';
import 'package:deek/utils/mytxt.dart';
import 'package:deek/utils/mytxtfield.dart';
import 'package:flutter/material.dart';
import 'package:deek/services/auth_page.dart';
import 'package:deek/home/widgets/home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =TextEditingController();

  final authPage = AuthPage();
  void signUp() async {
    final email = emailController.text;
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;
    if (password != confirmPassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(("Password don't match"))));
      return;
    }

    try {
      await authPage.signUpWithPasswordAndEmail(email, password);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Registration successful!")));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error =$e")));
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
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Mytxt(
                title: "EMAIL",
                color: Color.fromARGB(255, 124, 139, 161),
                size: 14,
                alignment: Alignment.centerLeft,
              ),
              mytextfield(
                controller: emailController,
                hintText: "Email",
                obscuretext: false,
              ),
              Mytxt(
                title: "PASSWORD",
                color: Color.fromARGB(255, 124, 139, 161),
                size: 14,
                alignment: Alignment.centerLeft,
              ),
              mytextfield(
                controller: passwordController,
                hintText: "Password",
                obscuretext: true,
              ),
              Mytxt(
                title: "CONFIRM PASSWORD",
                color: Color.fromARGB(255, 124, 139, 161),
                size: 14,
                alignment: Alignment.centerLeft,
              ),
              mytextfield(
                controller: confirmPasswordController,
                hintText: "Confirm Password",
                obscuretext: true,
                
              ),
              SizedBox(height: height * 0.02),
              Myelevatedbutton(
                title: 'Sign Up',
                onPressed: signUp,
                color: const Color(0xFF1A73E8),
                left: 9.0,
                right: 9.0,
                size: 50,
              ),
              SizedBox(height: height * 0.02),
              Mytxt(
                title: 'Or sign up with',
                color: Colors.white,
                size: 14,
                alignment: Alignment.center,
              ),
              SizedBox(height: height * 0.08),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.white60),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/Login');
                    },
                    child: const Text(
                      'Login',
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
