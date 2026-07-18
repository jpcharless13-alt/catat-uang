// lib/widgets/level_badge.dart
// Badge level pengguna — ditampilkan di dashboard.

import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/user_level.dart';
import 'package:catat_uang/services/level_service.dart';

class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final current = LevelService.getCurrentLevel();
    final progress = LevelService.getProgress();
    final next = LevelService.getNextLevel();
    final needed = LevelService.getTransaksiNeeded();

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                current.icon,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level Kamu',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTokens.outline,
                        letterSpacing: 0.05,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      current.name,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.primary,
                      ),
                    ),
                  ],
                ),
              ),
              // Transaksi count
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTokens.primaryFixed.withAlpha(80),
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                child: Text(
                  '${LevelService.hitungTotalTransaksi()} tx',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.primary,
                  ),
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 16),
            // Progress bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  current.name,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTokens.outline,
                  ),
                ),
                Text(
                  next.name,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTokens.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppTokens.surfaceVariant,
                valueColor: const AlwaysStoppedAnimation(AppTokens.primary),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$needed transaksi lagi untuk naik ke ${next.name}',
              style: TextStyle(
                fontFamily: 'Hanken Grotesk',
                fontSize: 13,
                color: AppTokens.onSurfaceVariant,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'Kamu sudah di level tertinggi! 🎉',
              style: TextStyle(
                fontFamily: 'Hanken Grotesk',
                fontSize: 13,
                color: AppTokens.statusSafe,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
