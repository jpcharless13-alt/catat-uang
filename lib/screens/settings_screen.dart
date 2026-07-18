// lib/screens/settings_screen.dart
// Settings / Profile — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/services/theme_service.dart';
import 'package:catat_uang/services/auth_service.dart';
import 'package:catat_uang/services/dummy_data_service.dart';
import 'package:catat_uang/screens/saldo_aman_settings_screen.dart';
import 'package:catat_uang/screens/backup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isGenerating = false;

  String get _currentPersona {
    final box = Hive.box('settings');
    final persona = box.get('user_persona_confirmed', defaultValue: 'genz');
    return persona as String;
  }

  String get _personaIconPath {
    switch (_currentPersona) {
      case 'genz':
        return 'assets/coffee/icons/persona/persona-genz.png';
      case 'ayah':
        return 'assets/coffee/icons/persona/persona-ayah.png';
      case 'ibu':
        return 'assets/coffee/icons/persona/persona-ibu.png';
      default:
        return 'assets/coffee/icons/persona/persona-genz.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTokens.backgroundFaint,
      appBar: AppBar(
        backgroundColor: AppTokens.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0xFF000000).withAlpha(15),
        title: Text(
          'Catat Uang',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTokens.primary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.containerMargin,
          vertical: 16,
        ),
        children: [
          // ─── Profile Card ───
          _buildProfileCard(isDark),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Financial Persona ───
          _buildSectionLabel('Financial Persona'),
          const SizedBox(height: AppTokens.innerElementGap),
          _buildPersonaSelector(isDark),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Preferences ───
          _buildSectionLabel('Preferences'),
          const SizedBox(height: AppTokens.innerElementGap),
          _buildPreferencesCard(isDark),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Account & Data ───
          _buildSectionLabel('Account & Data'),
          const SizedBox(height: AppTokens.innerElementGap),
          _buildAccountDataCard(isDark),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Logout ───
          _buildLogoutButton(),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Development ───
          _buildSectionLabel('Development'),
          const SizedBox(height: AppTokens.innerElementGap),
          _buildDevelopmentCard(isDark),
          const SizedBox(height: AppTokens.stackGap),

          // ─── Version ───
          Center(
            child: Text(
              'Catat Uang v1.0.0+1',
              style: TextStyle(fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.outline,
                letterSpacing: 0.05,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ─── Profile Card ───
  Widget _buildProfileCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Stack(
        children: [
          // Decorative gradient orb
          Positioned(
            top: -24,
            right: -24,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTokens.primaryFixed.withAlpha(100),
                    AppTokens.primaryFixed.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              // Avatar circle
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTokens.primaryContainer,
                  border: Border.all(
                    color: AppTokens.primary.withAlpha(50),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    _personaIconPath,
                    width: 32,
                    height: 32,
                    errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 28),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Name & email
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengguna Catat Uang',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTokens.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'user@catatuang.app',
                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                        fontSize: 14,
                        color: AppTokens.outline,
                      ),
                    ),
                  ],
                ),
              ),
              // Edit button
              GestureDetector(
                onTap: () {
                  // TODO: Navigate to edit profile
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTokens.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppTokens.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Section Label ───
  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(fontFamily: 'JetBrains Mono',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTokens.outline,
        letterSpacing: 0.05,
      ),
    );
  }

  // ─── Persona Selector ───
  Widget _buildPersonaSelector(bool isDark) {
    return Row(
      children: [
        _personaButton(
          iconPath: 'assets/coffee/icons/persona/persona-genz.png',
          label: 'Gen Z',
          value: 'genz',
          isDark: isDark,
        ),
        const SizedBox(width: 12),
        _personaButton(
          iconPath: 'assets/coffee/icons/persona/persona-ayah.png',
          label: 'Ayah',
          value: 'ayah',
          isDark: isDark,
        ),
        const SizedBox(width: 12),
        _personaButton(
          iconPath: 'assets/coffee/icons/persona/persona-ibu.png',
          label: 'Ibu',
          value: 'ibu',
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _personaButton({
    required String iconPath,
    required String label,
    required String value,
    required bool isDark,
  }) {
    final isActive = _currentPersona == value;
    final activeBg = isDark ? AppTokens.primary.withAlpha(40) : AppTokens.primaryFixed.withAlpha(60);
    final inactiveBg = isDark ? AppTokens.inverseSurface : AppTokens.surfaceWhite;

    return Expanded(
      child: GestureDetector(
        onTap: () async {
          final box = Hive.box('settings');
          await box.put('user_persona_confirmed', value);
          setState(() {});
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isActive ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            border: Border.all(
              color: isActive ? AppTokens.primary : AppTokens.outlineVariant,
              width: isActive ? 2 : 1,
            ),
            boxShadow: isActive ? AppTokens.cardShadow : null,
          ),
          child: Column(
            children: [
              Image.asset(iconPath, width: 32, height: 32,
                errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 28)),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppTokens.primary : AppTokens.onSurfaceVariant,
                  letterSpacing: 0.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Preferences Card ───
  Widget _buildPreferencesCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        children: [
          // Dark Mode toggle
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeService.themeNotifier,
            builder: (context, themeMode, _) {
              final isDarkMode = themeMode == ThemeMode.dark ||
                  (themeMode == ThemeMode.system &&
                      MediaQuery.platformBrightnessOf(context) == Brightness.dark);
              return _settingsTile(
                icon: Icons.dark_mode_outlined,
                iconColor: AppTokens.tertiary,
                title: 'Dark Mode',
                trailing: Switch(
                  value: isDarkMode,
                  activeColor: AppTokens.primary,
                  onChanged: (_) => ThemeService.toggleTheme(),
                ),
              );
            },
          ),
          Divider(height: 1, color: AppTokens.surfaceVariant),
          // Safe Balance Alerts
          _settingsTile(
            icon: Icons.notifications_active_outlined,
            iconColor: AppTokens.secondary,
            title: 'Safe Balance Alerts',
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTokens.outline,
              size: 24,
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SaldoAmanSettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ─── Account & Data Card ───
  Widget _buildAccountDataCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        children: [
          _settingsTile(
            icon: Icons.lock_outline,
            iconColor: AppTokens.statusCaution,
            title: 'Security & PIN',
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTokens.outline,
              size: 24,
            ),
            onTap: () {
              // TODO: Navigate to security screen
            },
          ),
          Divider(height: 1, color: AppTokens.surfaceVariant),
          _settingsTile(
            icon: Icons.cloud_sync_outlined,
            iconColor: AppTokens.primary,
            title: 'Backup & Restore',
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTokens.outline,
              size: 24,
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BackupScreen()),
              );
            },
          ),
          Divider(height: 1, color: AppTokens.surfaceVariant),
          _settingsTile(
            icon: Icons.info_outline,
            iconColor: AppTokens.outline,
            title: 'About App',
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTokens.outline,
              size: 24,
            ),
            onTap: () {
              // TODO: Navigate to about screen
            },
          ),
        ],
      ),
    );
  }

  // ─── Settings Tile ───
  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(25),
                borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.onSurface,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  // ─── Development Card ───
  Widget _buildDevelopmentCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        children: [
          _settingsTile(
            icon: Icons.science_outlined,
            iconColor: AppTokens.tertiary,
            title: 'Generate Dummy Data',
            trailing: _isGenerating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.chevron_right,
                    color: AppTokens.outline,
                    size: 24,
                  ),
            onTap: _isGenerating ? null : _showGenerateDummyDataDialog,
          ),
        ],
      ),
    );
  }

  void _showGenerateDummyDataDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        title: Text(
          'Generate Dummy Data?',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Ini akan menambahkan data dummy realistis (akun, transaksi 30 hari, budget, goals, wishlist) ke dalam app. Data yang sudah ada TIDAK akan dihapus.',
          style: TextStyle(fontFamily: 'Hanken Grotesk', fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontWeight: FontWeight.w500,
                color: AppTokens.outline,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isGenerating = true);
              try {
                final summary = await DummyDataService.generate();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(summary),
                      duration: const Duration(seconds: 4),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: AppTokens.error,
                      duration: const Duration(seconds: 4),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } finally {
                if (mounted) setState(() => _isGenerating = false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTokens.tertiary,
              foregroundColor: AppTokens.onTertiary,
            ),
            child: Text(
              'Generate',
              style: TextStyle(fontFamily: 'Sora', fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Logout Button ───
  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: () => _showLogoutDialog(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppTokens.error, width: 1.5),
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, size: 20, color: AppTokens.error),
            const SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTokens.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Logout Dialog ───
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        title: Text(
          'Keluar?',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Yakin ingin keluar dari aplikasi?',
          style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontWeight: FontWeight.w500,
                color: AppTokens.outline,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/welcome',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTokens.error,
              foregroundColor: AppTokens.onError,
            ),
            child: Text(
              'Keluar',
              style: TextStyle(fontFamily: 'Sora',fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
