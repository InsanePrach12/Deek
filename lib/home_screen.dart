import 'package:deek/utils/mycontainer.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
	const HomeScreen({super.key});

	@override
	State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
	Future<void> signOut() async {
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
							onPressed: signOut,
							style: ElevatedButton.styleFrom(
								backgroundColor: Colors.red,
								foregroundColor: Colors.white,
							),
							child: const Text('Sign Out'),
						),
					),
					GestureDetector(
						onTap: () {
							// Navigate to profile screen
							Navigator.pushNamed(context, '/Profile');
							
							},
							child: Container(
							width: 40,
							height: 40,
							margin: const EdgeInsets.only(right: 16.0),
							decoration: BoxDecoration(
								color: Colors.white,
								borderRadius: BorderRadius.circular(20),
							),
							child: const Icon(Icons.person, color: Color(0xFF0F172A)),
							),
						)

				],
			),
			body: Center(
				child: Column(
				  children: [
            MyContainer(),
            SizedBox(height: 20),
				    Text(
				    	"Welcome to Deek!",
				    	style: TextStyle(
				    		color: Colors.white,
				    		fontSize: 24,
				    		fontWeight: FontWeight.bold,
				    	),
				    ),
				  ],
				),
			),
		);
	}
}
