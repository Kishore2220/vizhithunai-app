import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/journey.dart';
import '../services/firestore_service.dart';
import '../services/journey_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  final _db = FirestoreService();
  List<EmergencyContact> _list = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _db.getProfile().then((p) => setState(() {
          _list = ((p['emergencyContacts'] ?? []) as List)
              .map((e) => EmergencyContact.fromMap(Map<String, dynamic>.from(e)))
              .toList();
          _loaded = true;
        }));
  }

  Future<void> _persist() async {
    await _db.saveContacts(_list);
    if (mounted) await context.read<JourneyController>().loadProfile();
  }

  Future<void> _add() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add emergency contact'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(hintText: 'Name')),
          const SizedBox(height: 10),
          TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration:
                  const InputDecoration(hintText: 'Phone (+91XXXXXXXXXX)')),
          const SizedBox(height: 10),
          const Text(
              'They will be called with your live location ONLY if you do not respond to the wake-up alerts. Make sure they agree.',
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Add (I have their consent)')),
        ],
      ),
    );
    if (ok == true && name.text.isNotEmpty && phone.text.length >= 10) {
      setState(() => _list.add(EmergencyContact(name.text.trim(), phone.text.trim())));
      await _persist();
    } else if (ok == true && mounted) {
      showMsg(context, 'Enter a valid name and phone number');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.blue,
        onPressed: _add,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('No emergency contacts yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _list.length,
                  itemBuilder: (_, i) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.health_and_safety,
                          color: AppColors.red),
                      title: Text(_list[i].name),
                      subtitle: Text(_list[i].phone),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          setState(() => _list.removeAt(i));
                          await _persist();
                        },
                      ),
                    ),
                  ),
                ),
    );
  }
}
