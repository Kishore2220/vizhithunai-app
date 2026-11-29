import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/journey_controller.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _db = FirestoreService();
  final _phone = TextEditingController();
  String _lang = 'en';
  bool _autoCall = true;
  bool _loaded = false;

  static const _langs = {
    'en': 'English',
    'ta': 'தமிழ் (Tamil)',
    'ml': 'മലയാളം (Malayalam)',
    'te': 'తెలుగు (Telugu)',
  };

  @override
  void initState() {
    super.initState();
    _db.getProfile().then((p) {
      setState(() {
        _lang = (p['language'] ?? 'en') as String;
        _phone.text = (p['phone'] ?? '') as String;
        _autoCall = (p['autoCall'] ?? true) as bool;
        _loaded = true;
      });
    });
  }

  Future<void> _save() async {
    await _db.updateProfile({
      'language': _lang,
      'phone': _phone.text.trim(),
      'autoCall': _autoCall,
    });
    if (mounted) {
      await context.read<JourneyController>().loadProfile();
      if (mounted) showMsg(context, 'Settings saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('Alert language',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _lang,
                  items: _langs.entries
                      .map((e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _lang = v!),
                ),
                const SizedBox(height: 20),
                const Text('My phone number (for AI wake-up call)',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      hintText: '10-digit number or +91XXXXXXXXXX'),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: _autoCall,
                  onChanged: (v) => setState(() => _autoCall = v),
                  title: const Text('AI voice call if I do not respond'),
                  subtitle:
                      const Text('You consent to an automated call to your number'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _save, child: const Text('Save')),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () async {
                    await AuthService().signOut();
                    if (context.mounted) {
                      Navigator.of(context).popUntil((r) => r.isFirst);
                      Navigator.pushReplacementNamed(context, '/');
                    }
                  },
                  child: const Text('Log out'),
                ),
              ],
            ),
    );
  }
}
