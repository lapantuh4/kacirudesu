
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/token_storage.dart';
import '../themes/app_colors.dart';
import '../themes/theme_controller.dart';
import '../themes/theme_ext.dart';
import '../widgets/app_drawer.dart';
import '../widgets/brand_mark.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TokenStorage _tokenStorage = TokenStorage();
  final AuthService _authService = AuthService();

  String nama = 'Memuat...';
  String email = 'Memuat...';
  String role = '-';

  bool _isLoading = true;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _ambilProfil();
  }

  Future<void> _ambilProfil() async {
    try {
      final user = await _tokenStorage.readUser();

      if (!mounted) return;

      setState(() {

      nama = user?.name ?? 'Pengguna';
      email = user?.email ?? '-';
      role = user?.role ?? '-';
      _isLoading = false;

      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        nama = 'Pengguna';
        email = '-';
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    setState(() => _isLoggingOut = true);

    try {
      await _authService.logout();

      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoggingOut = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal logout: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          children: [
            const Center(child: BrandMark(size: 88)),
            const SizedBox(height: 14),
            Text(
              _isLoading ? 'Memuat...' : nama,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isLoading ? 'Memuat...' : email,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            _InfoCard(
              children:  [
                _InfoRow(
              icon: Icons.badge_outlined,
              label: 'Peran',
              value: _isLoading
                  ? 'Memuat...'
                  : role == 'admin'
                      ? 'Admin'
                      : role == 'pelanggan'
                          ? 'Pelanggan'
                          : role,
            ),
                Divider(height: 1),
                _InfoRow(
                  icon: Icons.cloud_done_outlined,
                  label: 'Status',
                  value: 'Terhubung ke Supabase',
                ),
                Divider(height: 1),
                _InfoRow(
                  icon: Icons.info_outline_rounded,
                  label: 'Versi',
                  value: '0.1.0',
                ),
              ],
            ),
            const SizedBox(height: 18),
            _InfoCard(
              children: const [
                _InfoRow(
                  icon: Icons.storefront_outlined,
                  label: 'Aplikasi',
                  value: 'Kaciru Desu',
                ),
                Divider(height: 1),
                _InfoRow(
                  icon: Icons.link_rounded,
                  label: 'Platform',
                  value: 'Supabase',
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _ThemeSelector(),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _isLoggingOut ? null : _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.terracotta,
                side: const BorderSide(color: AppColors.terracotta),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: _isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout_rounded),
              label: Text(_isLoggingOut ? 'Logging out...' : 'Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorder),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.terracotta, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: context.textMuted,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.dark_mode_outlined,
                color: AppColors.terracotta,
                size: 22,
              ),
              const SizedBox(width: 12),
              Text(
                'Tampilan',
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.mode,
            builder: (context, mode, _) {
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final value in ThemeMode.values)
                    ChoiceChip(
                      label: Text(switch (value) {
                        ThemeMode.system => 'Sistem',
                        ThemeMode.light => 'Terang',
                        ThemeMode.dark => 'Gelap',
                      }),
                      selected: mode == value,
                      onSelected: (_) => ThemeController.setMode(value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
