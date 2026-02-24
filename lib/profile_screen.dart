import 'package:deek/services/auth_gate.dart';
import 'package:deek/services/auth_page.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final auth = AuthPage();
  Future<void> signOut() async {
    try {
      await auth.signOut();
      Navigator.pushReplacementNamed(context, '/Login');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error signing out: $error')));
      }
    }
  }
  // Stats (fixed two cards)
  int trips = 0;
  int takaSaved = 0;

  // Username and Email placeholders
  String username = "Name";
  String email = "No email";

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: const Text("Profile"),
        leading: IconButton(
          onPressed: () => Navigator.pushNamed(context, '/HomeScreen'),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
          child: Column(
            children: [
              SizedBox(height: screenHeight * 0.05),

              // Profile Avatar
              const CircleAvatar(
                radius: 70,
                backgroundColor: Color(0xFF1E293B),
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
              const SizedBox(height: 15),

              // Username
              Text(
                username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),

              // Email
              Text(
                email,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 30),

              //Stats Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatCard(title: "TRIPS", value: trips.toString()),
                  _StatCard(title: "TAKA SAVED", value: takaSaved.toString()),
                ],
              ),
              const SizedBox(height: 30),

              // Account Settings Title
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Account Settings",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenHeight * 0.022,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Edit Profile Tile
              _SettingsTile(
                icon: Icons.person,
                iconColor: Colors.blue,
                title: "Edit Profile",
                onTap: () {
                  // TODO: Navigate to edit profile
                },
              ),
              SizedBox(height: screenHeight * 0.015),

              // Log Out Tile
              _SettingsTile(
                icon: Icons.logout,
                iconColor: Colors.red,
                title: "Log Out",
                onTap: signOut,
              ),
              SizedBox(height: screenHeight * 0.08),

              // About App Button
              SizedBox(
                width: screenWidth * 0.7,
                height: screenHeight * 0.07,
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "About App",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              SizedBox(height: screenHeight * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stat Card Widget

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      width: screenWidth * 0.42,
      height: screenHeight * 0.12,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white54,
              fontSize: screenHeight * 0.015,
              letterSpacing: 1,
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: screenHeight * 0.03,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings Tile Widget

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      width: double.infinity,
      height: screenHeight * 0.07,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: icon != Icons.logout
            ? const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 18,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
