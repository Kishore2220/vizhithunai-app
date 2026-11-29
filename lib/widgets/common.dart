import 'package:flutter/material.dart';

import '../theme.dart';

/// Logo drawn in code so the app works without image assets.
/// (Replace with Image.asset('assets/logo.png') if you export the logo
/// from your poster.)
class VizhiLogo extends StatelessWidget {
  final double size;
  final bool dark;
  const VizhiLogo({super.key, this.size = 90, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dark ? Colors.white12 : AppColors.lightBlue,
            border: Border.all(color: AppColors.navy, width: size * 0.06),
          ),
        ),
        Icon(Icons.alarm, size: size * 0.62, color: AppColors.navy),
        Positioned(
          right: size * 0.02,
          top: size * 0.02,
          child: Icon(Icons.location_on, size: size * 0.34, color: AppColors.red),
        ),
        Positioned(
          bottom: size * 0.04,
          child: Icon(Icons.directions_bus_filled,
              size: size * 0.28, color: AppColors.yellow),
        ),
      ]),
    );
  }
}

class AppTitle extends StatelessWidget {
  final bool light;
  const AppTitle({super.key, this.light = false});

  @override
  Widget build(BuildContext context) {
    final c = light ? Colors.white : AppColors.navy;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text('விழித்துணை',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: c)),
      Text('VIZHITHUNAI',
          style: TextStyle(
              fontSize: 14,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
              color: c)),
    ]);
  }
}

class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF2FF), Colors.white],
          ),
        ),
        child: child,
      );
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const MenuTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 38, color: color),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}

void showMsg(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
