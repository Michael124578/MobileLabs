import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lab_work/services/presence_service.dart';
import 'package:lab_work/SensorLabScreen.dart';
import 'package:lab_work/widgets/dark_mode_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;
  StreamSubscription<DocumentSnapshot>? _sub;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((snapshot) {
      if (!mounted) return;
      setState(() {
        profile = snapshot.data();
        loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sensors),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SensorLabScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await PresenceService.stop();
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const DarkModeTile(),
          Expanded(
            child: !loaded
                ? const Center(child: CircularProgressIndicator())
                : profile == null
                ? const Center(child: Text('No profile yet'))
                : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Name: ${profile!['name'] ?? ''}'),
                  const SizedBox(height: 8),
                  Text('Email: ${profile!['email'] ?? ''}'),
                  const SizedBox(height: 8),
                  Text('Phone: ${profile!['phone'] ?? ''}'),
                  const SizedBox(height: 8),
                  Text('Game Style: ${profile!['gameStyle'] ?? ''}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}