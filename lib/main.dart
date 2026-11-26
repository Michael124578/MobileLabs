import 'package:flutter/material.dart';
import 'package:lab_work/WanderlyApp.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:lab_work/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const WanderlyApp());
}


















