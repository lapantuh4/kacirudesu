import 'package:flutter/material.dart';
import 'package:kaciru_desu/pages/foods_page.dart';
import 'package:kaciru_desu/pages/histori_page.dart';
import 'package:kaciru_desu/pages/dashboard_page.dart';
import 'package:kaciru_desu/pages/kasir_page.dart';
import 'package:kaciru_desu/pages/login_page.dart';
import 'package:kaciru_desu/pages/profile_page.dart';
import 'package:kaciru_desu/pages/register_page.dart';
import 'package:kaciru_desu/pages/splash_page.dart';
import 'package:kaciru_desu/themes/dark_mode.dart';
import 'package:kaciru_desu/themes/light_mode.dart';
import 'package:kaciru_desu/pages/customer_home_page.dart';
import 'package:kaciru_desu/services/session_manager.dart';
import 'package:kaciru_desu/widgets/admin_guard.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: const SplashPage(),
      theme: lightMode,
      darkTheme: darkMode,
      debugShowCheckedModeBanner: false,
      routes: {
        '/splash': (context) => const SplashPage(),
        '/profile': (context) => const ProfilePage(),
        '/kasir': (context) => const KasirPage(),
        '/histori': (context) => const HistoriPage(),
        '/foods': (context) => const AdminGuard(
            child: FoodsPage(),
          ),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/dashboard': (context) => const AdminGuard(
            child: DashboardPage(),
          ),

        '/home': (context) => const CustomerHomePage(),
      },
    );
  }
}
