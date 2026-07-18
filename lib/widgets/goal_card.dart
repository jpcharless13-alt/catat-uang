// lib/widgets/goal_card.dart
// GoalCard — single saving goal with progress bar and deposit action

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/utils/app_theme.dart';

class GoalCard extends StatelessWidget {
  final FinancialGoal goal;
  final VoidCallback? onTapAddDeposit;

  const GoalCard({
    super.key,
    required this.goal,
    this.onTapAddDeposit,
  });

  // ── Icon selection based on goal name keywords ──
  Widget _goalIcon(String name, Color color) {
    final lower = name.toLowerCase();
    if (lower.contains('motor') || lower.contains('mobil') || lower.contains('kendaraan')) {
      return Icon(Icons.two_wheeler_rounded, color: color, size: 24);
    }
    if (lower.contains('rumah') || lower.contains('properti')) {
      return Icon(Icons.home_rounded, color: color, size: 24);
    }
    if (lower.contains('liburan') || lower.contains('travel') || lower.contains('jalan')) {
      return Icon(Icons.flight_rounded, color: color, size: 24);
    }
    if (lower.contains('pendidikan') || lower.contains('sekolah') || lower.contains('kuliah')) {
      return Icon(Icons.school_rounded, color: color, size: 24);
    }
    if (lower.contains('laptop') || lower.contains('komputer') || lower.contains('gadget')) {
      return Icon(Icons.laptop_mac_rounded, color: color, size: 24);
    }
    if (lower.contains('nikah') || lower.contains('pernikahan')) {
      return Icon(Icons.favorite_rounded, color: color, size: 24);
    }
    if (lower.contains('darurat') || lower.contains('emergency')) {
      return Icon(Icons.shield_rounded, color: color, size: 24);
    }
    return Image.asset('assets/coffee/icons/akun/tabungan.png', width: 24, height: 24);
  }

  // ── Progress bar color based on percentage ──
  Color _progressColor(double pct) {
    if (pct >= 1.0) return AppTokens.statusSafe;
    if (pct >= 0.6) return AppTokens.secondary;
    if (pct >= 0.3) return AppTokens.statusCaution;
    return AppTokens.statusCritical;
  }

  // ── Deadline human-readable label ──
  String _deadlineLabel(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now).inDays;
    if (diff < 0) return 'Jatuh tempo';
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Besok';
    if (diff <= 30) return '$diff hari lagi';
    final months = (diff / 30).floor();
    if (months < 12) return '$months bulan lagi';
    final years = (months / 12).floor();
    final remainMonths = months % 12;
    if (remainMonths == 0) return '$years tahun lagi';
    return '$years thn $remainMonths bln lagi';
  }

  // ── Currency formatter ──
  String _formatRp(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    final progress = goal.targetNominal > 0
        ? (goal.danaTerkumpul / goal.targetNominal).clamp(0.0, 1.0)
        : 0.0;
    final pctDisplay = (progress * 100).toInt();
    final remaining = (goal.targetNominal - goal.danaTerkumpul).clamp(0.0, double.infinity);
    final color = _progressColor(progress);
    final icon = _goalIcon(goal.namaTujuan, color);

    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header: icon circle + goal name + deadline ───
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withAlpha(26),
                    shape: BoxShape.circle,
                  ),
                  child: icon,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.namaTujuan,
                        style: TextStyle(fontFamily: 'Sora',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _deadlineLabel(goal.targetTanggal),
                        style: AppTypography.labelMono.copyWith(
                          color: AppTokens.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTokens.stackGap),

            // ─── Amount: collected / target ───
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _formatRp(goal.danaTerkumpul),
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface,
                  ),
                ),
                Text(
                  ' / ${_formatRp(goal.targetNominal)}',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.outline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ─── Progress bar (8px, rounded, color-coded) ───
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              child: SizedBox(
                height: 8,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        // Track
                        Container(
                          width: constraints.maxWidth,
                          decoration: BoxDecoration(
                            color: AppTokens.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                          ),
                        ),
                        // Fill
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          width: constraints.maxWidth * progress,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ─── Percentage + remaining text ───
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$pctDisplay%',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  '${_formatRp(remaining)} tersisa',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTokens.stackGap),

            // ─── Tambah Setoran button ───
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onTapAddDeposit,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  'Tambah Setoran',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTokens.primary,
                  side: const BorderSide(color: AppTokens.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
