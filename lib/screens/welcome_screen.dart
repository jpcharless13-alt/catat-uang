// lib/screens/welcome_screen.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // Welcome screen is root — prevent back navigation
        // On web, this prevents accidental back to blank page
      },
      child: Scaffold(
        backgroundColor: AppTokens.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                // Logo
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTokens.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    size: 44,
                    color: AppTokens.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Catat Uang',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTokens.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Atur keuangan bisnismu dengan mudah',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    color: AppTokens.outline,
                  ),
                ),
                const SizedBox(height: 48),
                // Login button
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTokens.primary,
                      foregroundColor: AppTokens.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Login',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Register button
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/register');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTokens.primary,
                      side: BorderSide(color: AppTokens.primary, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Daftar Akun Baru',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Catat Uang — tahu keuangmu, kembangkan bisnismu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    color: AppTokens.outline,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
