import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
	const HomeScreen({super.key});

	@override
	State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
	Future<void> _signOut() async {
		try {
			await Supabase.instance.client.auth.signOut();
			Navigator.pushReplacementNamed(context, '/Login');
		} catch (error) {
			if (mounted) {
				ScaffoldMessenger.of(
					context,
				).showSnackBar(SnackBar(content: Text('Error signing out: $error')));
			}
		}
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: const Color(0xFF0F172A),
			appBar: AppBar(
				backgroundColor: const Color(0xFF0F172A),
				elevation: 0,
				actions: [
					Padding(
						padding: const EdgeInsets.all(16.0),
						child: ElevatedButton(
							onPressed: _signOut,
							style: ElevatedButton.styleFrom(
								backgroundColor: Colors.red,
								foregroundColor: Colors.white,
							),
							child: const Text('Sign Out'),
						),
					),
				],
			),
			body: const Center(
				child: Text(
					"Welcome to Deek!",
					style: TextStyle(
						color: Colors.white,
						fontSize: 24,
						fontWeight: FontWeight.bold,
					),
				),
			),
		);
	}
}
