import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/journey_controller.dart';
import '../theme.dart';

class WakeAlertScreen extends StatelessWidget {
  const WakeAlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final j = context.watch<JourneyController>();
    final dest = j.destination?.name ?? 'your stop';

    // Auto-close if the alarm was stopped elsewhere.
    if (!j.alarmRinging) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
      });
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.alarm, size: 150, color: AppColors.yellow),
                const SizedBox(height: 24),
                Text(
                  j.missedStop
                      ? 'You may have passed\n$dest!'
                      : 'Your Destination\nis Approaching!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text('$dest • ${(j.distanceMeters / 1000).toStringAsFixed(1)} km',
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 16),
                const Text('Please Wake Up!',
                    style: TextStyle(
                        color: AppColors.yellow,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green),
                    onPressed: () => j.dismissAlarm(),
                    child: const Text("I'm Awake - Dismiss"),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.yellow,
                        foregroundColor: Colors.black),
                    onPressed: () => j.snooze(minutes: 5),
                    child: const Text('Snooze (5 min)'),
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
