// lib/widgets/net_worth_card.dart

import 'package:catat_uang/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Large card showing net worth breakdown: total assets, total debts, net worth.
class NetWorthCard extends StatelessWidget {
  final double totalAssets;
  final double totalDebts;
  final double netWorth;

  const NetWorthCard({
    super.key,
    required this.totalAssets,
    required this.totalDebts,
    required this.netWorth,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final isPositive = netWorth >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: label + info icon ──
          Row(
            children: [
              Text(
                'Total Kekayaan Bersih',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppTokens.outline,
              ),
            ],
          ),

          const SizedBox(height: AppTokens.innerElementGap),

          // ── Large net worth amount (display-financial-mobile) ──
          Text(
            currency.format(netWorth),
            style: AppTypography.displayFinancialMobile.copyWith(
              color: isPositive
                  ? AppTokens.statusSafe
                  : AppTokens.statusCritical,
            ),
          ),

          const SizedBox(height: AppTokens.stackGap),

          // ── Divider ──
          const Divider(
            color: AppTokens.surfaceVariant,
            thickness: 1,
            height: 1,
          ),

          const SizedBox(height: AppTokens.stackGap),

          // ── 2-col grid: Total Aset | Total Utang ──
          Row(
            children: [
              Expanded(
                child: _BreakdownTile(
                  label: 'Total Aset',
                  amount: currency.format(totalAssets),
                  icon: Icons.arrow_upward_rounded,
                  color: AppTokens.statusSafe,
                ),
              ),
              Expanded(
                child: _BreakdownTile(
                  label: 'Total Utang',
                  amount: currency.format(totalDebts),
                  icon: Icons.arrow_downward_rounded,
                  color: AppTokens.statusCritical,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Single breakdown row (icon badge + label + amount).
class _BreakdownTile extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color color;

  const _BreakdownTile({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Icon badge
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: AppTokens.innerElementGap),

        // Label + amount
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
