// lib/widgets/bottom_nav_with_fab.dart
// Coffee Theme Bottom Nav: Home | Stats | FAB(+) | Wallet | More

import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';

class BottomNavWithFab extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onFabTap;

  const BottomNavWithFab({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onFabTap,
  });

  // Icon paths for coffee theme
  static const _activeIcons = [
    'assets/coffee/icons/navigasi/nav-home.png',
    'assets/coffee/icons/navigasi/nav-stats.png',
    null, // FAB placeholder
    'assets/coffee/icons/navigasi/nav-wallet.png',
    'assets/coffee/icons/navigasi/nav-more.png',
  ];

  static const _inactiveIcons = [
    'assets/coffee/icons/bottom-nav/nav-home-inactive.png',
    'assets/coffee/icons/bottom-nav/nav-stats-inactive.png',
    null, // FAB placeholder
    'assets/coffee/icons/bottom-nav/nav-wallet-inactive.png',
    'assets/coffee/icons/bottom-nav/nav-more-inactive.png',
  ];

  static const _labels = ['Home', 'Stats', '', 'Wallet', 'More'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTokens.inverseSurface : AppTokens.surface,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(15),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppTokens.surfaceContainerHigh.withAlpha(50)
                : AppTokens.surfaceVariant.withAlpha(128),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context, index: 0, isDark: isDark),
              _buildNavItem(context, index: 1, isDark: isDark),
              // FAB di tengah
              _buildFab(context, isDark: isDark),
              _buildNavItem(context, index: 3, isDark: isDark),
              _buildNavItem(context, index: 4, isDark: isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required bool isDark,
  }) {
    final isSelected = currentIndex == index;
    final activeBg = isDark ? AppTokens.secondary : AppTokens.secondaryContainer;
    final activeFg = isDark ? AppTokens.secondaryContainer : AppTokens.onSecondaryContainer;
    final inactiveFg = isDark ? AppTokens.outline : AppTokens.onSurfaceVariant;

    final iconPath = isSelected ? _activeIcons[index] : _inactiveIcons[index];
    final label = _labels[index];

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: isSelected
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                color: activeBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              iconPath!,
              width: 24,
              height: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeFg : inactiveFg,
                letterSpacing: 0.05,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab(BuildContext context, {required bool isDark}) {
    return GestureDetector(
      onTap: onFabTap,
      child: Container(
        width: 56,
        height: 56,
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: isDark ? AppTokens.primaryFixedDim : AppTokens.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppTokens.primaryFixedDim : AppTokens.primary)
                  .withAlpha(80),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: isDark ? AppTokens.inverseSurface : AppTokens.surface,
            width: 4,
          ),
        ),
        child: Image.asset(
          'assets/coffee/icons/navigasi/nav-fab.png',
          width: 28,
          height: 28,
          color: isDark ? AppTokens.onPrimaryFixed : AppTokens.onPrimary,
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
    );
  }
}
