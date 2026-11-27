import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lab_work/SignUpScreen.dart';
import 'package:lab_work/WelcomeScreen.dart';
import 'package:lab_work/services/presence_service.dart';

Future<void> openAfterAuth(BuildContext context) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return;

  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!context.mounted) return;

    if (doc.exists) {
      PresenceService.start();
      final name = doc.data()?['name']?.toString() ?? 'Gamer';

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