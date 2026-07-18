// lib/widgets/calendar_day_cell.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Widget untuk satu cell di kalender.
/// Tampilan: tanggal di atas, angka di bawah.
class CalendarDayCell extends StatelessWidget {
  final DateTime date;
  final double? income;
  final double? expense;
  final bool isToday;
  final bool isSelected;
  final bool isCurrentMonth;
  final VoidCallback? onTap;

  const CalendarDayCell({
    super.key,
    required this.date,
    this.income,
    this.expense,
    this.isToday = false,
    this.isSelected = false,
    this.isCurrentMonth = true,
    this.onTap,
  });

  bool get _hasData =>
      (income != null && income! > 0) || (expense != null && expense! > 0);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppTheme.primaryDark.withAlpha(50)
                  : AppTheme.primaryLight.withAlpha(30))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isToday
              ? Border.all(
                  color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                  width: 1.5,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tanggal
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    isToday ? FontWeight.bold : FontWeight.normal,
                color: isCurrentMonth
                    ? (isToday
                        ? (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                        : (isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight))
                    : (isDark
                        ? AppTheme.textHintDark
                        : AppTheme.textHintLight),
              ),
            ),
            // Angka transaksi
            if (_hasData) ...[
              const SizedBox(height: 1),
              if (expense != null && expense! > 0)
                Text(
                  _formatShort(expense!),
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.expenseDark : AppTheme.expenseLight,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              if (income != null && income! > 0)
                Text(
                  _formatShort(income!),
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.incomeDark : AppTheme.incomeLight,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ] else if (isCurrentMonth) ...[
              const SizedBox(height: 1),
              Text(
                '·',
                style: TextStyle(
                  fontSize: 8,
                  color: isDark
                      ? AppTheme.textHintDark
                      : AppTheme.textHintLight,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Format angka ke pendek: 350000 → 350rb, 1500000 → 1.5jt.
  String _formatShort(double value) {
    if (value >= 1000000) {
      final juta = value / 1000000;
      return '${juta.toStringAsFixed(juta == juta.roundToDouble() ? 0 : 1)}jt';
    } else if (value >= 1000) {
      final rb = value / 1000;
      return '${rb.toStringAsFixed(rb == rb.roundToDouble() ? 0 : 0)}rb';
    }
    return value.toStringAsFixed(0);
  }
}
