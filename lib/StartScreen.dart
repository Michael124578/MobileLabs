import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lab_work/screens/auth_screen.dart';
import 'package:lab_work/utils/auth_navigation.dart';

class StartScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const StartScreen({super.key, required this.onToggleTheme});

  Future<void> _startExploring(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AuthScreen(),
        ),
      );
    } else {
      await openAfterAuth(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              child: Icon(
                Icons.videogame_asset,
                color: Theme.of(context).colorScheme.onSurface,
                size: 30,
              ),
            ),

            SizedBox.fromSize(
              size: const Size.fromHeight(10),
            ),

            Text(
              'WandelyApp',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),

            Text(
              'Your adventure starts here',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),

            SizedBox.fromSize(
              size: const Size.fromHeight(20),
            ),

            ElevatedButton(
              onPressed: () => _startExploring(context),
              child: const Text('Start Exploring'),
            ),

            SizedBox.fromSize(
              size: const Size.fromHeight(5),
            ),

            TextButton(
              onPressed: onToggleTheme,
              child: const Text('Toggle Theme'),
            ),
          ],
        ),
      ),
    );
  }
}