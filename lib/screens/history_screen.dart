import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/journey.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Color _color(String s) => switch (s) {
        'arrived' => AppColors.green,
        'missed' => AppColors.red,
        'active' => AppColors.blue,
        _ => AppColors.muted,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel History')),
      body: StreamBuilder<List<JourneyRecord>>(
        stream: FirestoreService().journeyHistory(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const Center(child: Text('No journeys yet'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final r = items[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.directions_bus,
                      color: AppColors.blue),
                  title: Text(r.destination,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      DateFormat('dd MMM yyyy, hh:mm a').format(r.startedAt)),
                  trailing: Chip(
                    label: Text(r.status.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 11)),
                    backgroundColor: _color(r.status),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
