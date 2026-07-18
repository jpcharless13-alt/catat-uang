// lib/screens/main_scaffold.dart
// Main Scaffold with IndexedStack — Bottom Nav always visible
// Tabs: Home (0) | Stats (1) | FAB (2) | Wallet (3) | More (4)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:catat_uang/widgets/bottom_nav_with_fab.dart';
import 'package:catat_uang/screens/dashboard_screen.dart';
import 'package:catat_uang/screens/statistics_screen.dart';
import 'package:catat_uang/screens/wallet_screen.dart';
import 'package:catat_uang/screens/settings_screen.dart';
import 'package:catat_uang/screens/transaction_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _navIndex = 0;

  // Index mapping: BottomNav index -> screen index
  // BottomNav: 0=Home, 1=Stats, 2=FAB, 3=Wallet, 4=More
  // Screen:   0=Home, 1=Stats,        3=Wallet, 4=Settings
  late final List<Widget> _screens = [
    DashboardScreen(
      onNavigateToTab: (index) => setState(() => _navIndex = index),
    ),
    const StatisticsScreen(),
    const SizedBox.shrink(), // Placeholder for FAB (index 2)
    const WalletScreen(),
    const SettingsScreen(),
  ];

  void _onNavTap(int index) {
    if (index == 2) return; // FAB, not a nav tab
    setState(() => _navIndex = index);
  }

  void _onFabTap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TransactionScreen(initialType: 'pengeluaran'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _navIndex != 0) {
          // If not on Home, go back to Home
          setState(() => _navIndex = 0);
        } else if (!didPop && _navIndex == 0) {
          // If on Home, minimize app
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _navIndex,
          children: _screens,
        ),
        bottomNavigationBar: BottomNavWithFab(
          currentIndex: _navIndex,
          onTap: _onNavTap,
          onFabTap: _onFabTap,
        ),
      ),
    );
  }
}
