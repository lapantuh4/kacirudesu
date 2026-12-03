
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/token_storage.dart';
import '../themes/app_colors.dart';
import '../themes/theme_controller.dart';
import '../themes/theme_ext.dart';
import 'brand_mark.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final TokenStorage _storage = TokenStorage();

  late Future<User?> _userFuture;

  static const List<_DrawerItem> _adminItems = [
    _DrawerItem(
      label: 'Dashboard',
      route: '/dashboard',
      icon: Icons.dashboard_rounded,
    ),
    _DrawerItem(
      label: 'Transaksi',
      route: '/kasir',
      icon: Icons.point_of_sale_rounded,
    ),
    _DrawerItem(
      label: 'Menu Produk',
      route: '/foods',
      icon: Icons.restaurant_menu_rounded,
    ),
    _DrawerItem(
      label: 'Histori',
      route: '/histori',
      icon: Icons.receipt_long_rounded,
    ),
    _DrawerItem(
      label: 'Profile',
      route: '/profile',
      icon: Icons.person_rounded,
    ),
  ];

  static const List<_DrawerItem> _pelangganItems = [
    _DrawerItem(
      label: 'Home',
      route: '/home',
      icon: Icons.home_rounded,
    ),
    _DrawerItem(
      label: 'Transaksi',
      route: '/kasir',
      icon: Icons.point_of_sale_rounded,
    ),
    _DrawerItem(
      label: 'Histori',
      route: '/histori',
      icon: Icons.receipt_long_rounded,
    ),
    _DrawerItem(
      label: 'Profile',
      route: '/profile',
      icon: Icons.person_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _userFuture = _storage.readUser();
  }

  void _goTo(
    BuildContext context,
    String route,
    bool isSelected,
    String homeRoute,
  ) {
    final navigator = Navigator.of(context);
    navigator.pop();

    if (isSelected) return;

    navigator.pushNamedAndRemoveUntil(
      route,
      (route) => route.settings.name == homeRoute,
    );
  }

  void _logout(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Drawer(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final isAdmin = snapshot.data?.isAdmin ?? false;

        final items = isAdmin ? _adminItems : _pelangganItems;
        final homeRoute = isAdmin ? '/dashboard' : '/home';

        final currentRoute = ModalRoute.of(context)?.settings.name;

        return Drawer(
          backgroundColor: context.cardColor,
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  decoration: const BoxDecoration(
                    color: AppColors.terracotta,
                    borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Row(
                    children: [
                      BrandMark(size: 58),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'KACIRU-',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                              ),
                            ),
                            Text(
                              'DESU-',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Kasir sederhana',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final selected = currentRoute == item.route;

                      return ListTile(
                        selected: selected,
                        selectedTileColor: AppColors.terracotta,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        leading: Icon(
                          item.icon,
                          color: selected ? Colors.white : context.textPrimary,
                        ),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            color: selected ? Colors.white : context.textPrimary,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        onTap: () => _goTo(
                          context,
                          item.route,
                          selected,
                          homeRoute,
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: ThemeController.mode,
                  builder: (context, mode, _) {
                    final systemDark =
                        MediaQuery.platformBrightnessOf(context) ==
                            Brightness.dark;
                    final isDark = mode == ThemeMode.dark ||
                        (mode == ThemeMode.system && systemDark);

                    return SwitchListTile.adaptive(
                      value: isDark,
                      onChanged: (value) => ThemeController.setMode(
                        value ? ThemeMode.dark : ThemeMode.light,
                      ),
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: context.textPrimary,
                      ),
                      title: Text(
                        'Mode Gelap',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 14),
                    );
                  },
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: Icon(
                      Icons.logout_rounded,
                      color: context.textPrimary,
                    ),
                    title: Text(
                      'Logout',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _logout(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DrawerItem {
  final String label;
  final String route;
  final IconData icon;

  const _DrawerItem({
    required this.label,
    required this.route,
    required this.icon,
  });
}
