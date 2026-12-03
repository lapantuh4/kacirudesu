
import 'dart:async';

import 'package:flutter/material.dart';

import '../services/token_storage.dart';
import '../themes/app_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final TokenStorage _storage = TokenStorage();

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 1600));

    final hasSession = await _storage.hasSession();

    if (!mounted) return;

    if (!hasSession) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final user = await _storage.readUser();

    if (!mounted) return;

    if (user == null) {
      await _storage.clear();

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final destination = user.isAdmin ? '/dashboard' : '/home';

    Navigator.pushReplacementNamed(context, destination);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.terracotta,
      body: SizedBox.expand(
        child: Image.asset(
          'assets/splash.png',
          fit: BoxFit.contain,
          semanticLabel: 'Kaciru Desu',
        ),
      ),
    );
  }
}
