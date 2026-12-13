import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:lab_work/WanderlyApp.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:lab_work/firebase_options.dart';
import 'package:lab_work/services/presence_service.dart';
import 'package:lab_work/state/favorites_cubit.dart';
import 'package:lab_work/state/theme_controller.dart';
import 'package:lab_work/utils/user_identity.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (await UserIdentity.isSignedUp()) {
    PresenceService.start();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        BlocProvider(create: (_) => FavoritesCubit()..load()),
      ],
      child: const WanderlyApp(),
    ),
  );
}