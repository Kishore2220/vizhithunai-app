import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/alert_service.dart';
import 'services/journey_controller.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AlertService.instance.init();
  runApp(
    ChangeNotifierProvider(
      create: (_) => JourneyController(),
      child: const VizhithunaiApp(),
    ),
  );
}

class VizhithunaiApp extends StatelessWidget {
  const VizhithunaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VIZHITHUNAI',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
      routes: {'/home': (_) => const HomeScreen()},
    );
  }
}

/// Used by the splash screen to decide where to go.
bool get isLoggedIn => FirebaseAuth.instance.currentUser != null;
