import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:lab_work/screens/auth_screen.dart';
import 'package:lab_work/state/theme_controller.dart';
import 'package:lab_work/utils/auth_navigation.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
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
                  onPressed: () => context.read<ThemeController>().toggle(),
                  child: const Text('Toggle Theme'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}