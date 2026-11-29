import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/journey_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'destination_screen.dart';
import 'emergency_screen.dart';
import 'history_screen.dart';
import 'live_tracking_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _go(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final j = context.watch<JourneyController>();
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const VizhiLogo(size: 48),
                  const SizedBox(width: 10),
                  const AppTitle(),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_none,
                        color: AppColors.navy),
                    onPressed: () {},
                  ),
                ]),
                const SizedBox(height: 18),
                // Banner
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                        colors: [AppColors.blue, AppColors.navy]),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Icon(Icons.directions_bus_filled,
                          size: 56, color: Colors.white),
                      Icon(Icons.directions_bus,
                          size: 56, color: AppColors.yellow),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8)
                    ],
                  ),
                  child: Column(children: [
                    Text(
                        j.active
                            ? 'Journey to ${j.destination!.name}'
                            : 'Your Journey Awaits!',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: Icon(j.active ? Icons.map : Icons.play_arrow),
                      label: Text(j.active ? 'Open Live Tracking' : 'Start Journey'),
                      onPressed: () => _go(
                          context,
                          j.active
                              ? const LiveTrackingScreen()
                              : const DestinationScreen()),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.5,
                    children: [
                      MenuTile(
                          icon: Icons.location_on,
                          label: 'Live Tracking',
                          color: AppColors.red,
                          onTap: () => j.active
                              ? _go(context, const LiveTrackingScreen())
                              : showMsg(context, 'Start a journey first')),
                      MenuTile(
                          icon: Icons.history,
                          label: 'History',
                          color: AppColors.blue,
                          onTap: () => _go(context, const HistoryScreen())),
                      MenuTile(
                          icon: Icons.settings,
                          label: 'Settings',
                          color: AppColors.blue,
                          onTap: () => _go(context, const SettingsScreen())),
                      MenuTile(
                          icon: Icons.health_and_safety,
                          label: 'Emergency\nContact',
                          color: AppColors.red,
                          onTap: () => _go(context, const EmergencyScreen())),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
