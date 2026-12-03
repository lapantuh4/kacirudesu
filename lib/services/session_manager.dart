import 'package:flutter/material.dart';
import 'token_storage.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

bool _handlingUnauthorized = false;

Future<void> handleUnauthorized(TokenStorage storage) async {
  if (_handlingUnauthorized) return;

  _handlingUnauthorized = true;

  try {
    await storage.clear();

    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  } finally {
    _handlingUnauthorized = false;
  }
}