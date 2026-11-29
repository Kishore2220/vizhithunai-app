import 'package:flutter/material.dart';

import '../main.dart' show isLoggedIn;
import '../theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (isLoggedIn) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              const VizhiLogo(size: 130),
              const SizedBox(height: 20),
              const AppTitle(),
              const SizedBox(height: 8),
              const Text('Smart Travel Wake-Up Assistant',
                  style: TextStyle(color: AppColors.muted, fontSize: 14)),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text('"Never Miss Your Stop Again!"',
                    style: TextStyle(
                        color: Colors.white, fontStyle: FontStyle.italic)),
              ),
              const Spacer(flex: 2),
              const Icon(Icons.directions_bus_filled,
                  size: 64, color: AppColors.blue),
              const SizedBox(height: 24),
              const CircularProgressIndicator(strokeWidth: 3),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
