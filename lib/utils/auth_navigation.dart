import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:lab_work/SignUpScreen.dart';
import 'package:lab_work/WelcomeScreen.dart';

Future<void> openAfterAuth(BuildContext context) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return;

  try {
    final snapshot = await FirebaseDatabase.instance
        .ref('users/${user.uid}')
        .get();

    if (!context.mounted) return;

    if (snapshot.exists) {
      final name =
          snapshot.child('name').value?.toString() ?? 'Traveler';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WelcomeScreen(name: name),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const SignUpScreen(),
        ),
      );
    }
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not load your profile: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
