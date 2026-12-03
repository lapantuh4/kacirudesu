
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaciru_desu/pages/foods_page.dart';
import 'package:kaciru_desu/pages/histori_page.dart';
import 'package:kaciru_desu/pages/dashboard_page.dart';
import 'package:kaciru_desu/pages/kasir_page.dart';
import 'package:kaciru_desu/pages/login_page.dart';
import 'package:kaciru_desu/pages/profile_page.dart';
import 'package:kaciru_desu/pages/register_page.dart';
import 'package:kaciru_desu/themes/light_mode.dart';
import 'package:kaciru_desu/pages/customer_home_page.dart';

void main() {
  final pages = <String, Widget>{
    'login': const LoginPage(),
    'register': const RegisterPage(),
    'dashboard': const DashboardPage(),
    'customer home': const CustomerHomePage(),
    'kasir': const KasirPage(),
    'foods': const FoodsPage(),
    'histori': const HistoriPage(),
    'profile': const ProfilePage(),
  };

  for (final entry in pages.entries) {
    testWidgets('smoke ${entry.key} pada layar kecil', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(theme: lightMode, home: entry.value),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('drawer dapat dibuka dari dashboard', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: lightMode, home: const DashboardPage()),
    );
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Menu Produk'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
