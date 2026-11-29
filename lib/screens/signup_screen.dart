import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/common.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;

  Future<void> _signup() async {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().length < 10 ||
        _pass.text.length < 6) {
      showMsg(context, 'Enter name, 10-digit mobile and a 6+ character password');
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthService()
          .signUp(_name.text.trim(), _phone.text.trim(), _pass.text);
      if (mounted) {
        Navigator.of(context).popUntil((r) => r.isFirst);
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) showMsg(context, 'Sign up failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: GradientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const VizhiLogo(size: 80),
            const SizedBox(height: 24),
            TextField(
                controller: _name,
                decoration: const InputDecoration(
                    hintText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 14),
            TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    hintText: 'Mobile Number (used for AI wake-up call)',
                    prefixIcon: Icon(Icons.phone_outlined))),
            const SizedBox(height: 14),
            TextField(
                controller: _pass,
                obscureText: true,
                decoration: const InputDecoration(
                    hintText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline))),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _busy ? null : _signup,
              child: _busy
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Sign Up'),
            ),
          ]),
        ),
      ),
    );
  }
}
