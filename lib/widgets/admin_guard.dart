import 'package:flutter/material.dart';

import '../services/token_storage.dart';

class AdminGuard extends StatefulWidget {
  final Widget child;

  const AdminGuard({
    super.key,
    required this.child,
  });

  @override
  State<AdminGuard> createState() => _AdminGuardState();
}

class _AdminGuardState extends State<AdminGuard> {
  final TokenStorage _storage = TokenStorage();

  bool _checking = true;
  bool _authorized = false;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    final token = await _storage.readToken();
    final user = await _storage.readUser();

    if (!mounted) return;

    if (token == null || token.isEmpty || user == null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
      return;
    }

    if (!user.isAdmin) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
      );
      return;
    }

    setState(() {
      _authorized = true;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_authorized) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}