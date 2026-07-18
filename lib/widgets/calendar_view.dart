// lib/widgets/calendar_view.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/widgets/calendar_day_cell.dart';

/// Data transaksi per hari.
class DayTransactionData {
  final double income;
  final double expense;

  const DayTransactionData({this.income = 0, this.expense = 0});
}

/// Kalender bulanan yang menampilkan angka transaksi per hari.
class CalendarView extends StatelessWidget {
  final DateTime month;
  final Map<DateTime, DayTransactionData> data;
  final DateTime? selectedDate;
  final ValueChanged<DateTime>? onDateSelected;

  const CalendarView({
    super.key,
    required this.month,
    required this.data,
    this.selectedDate,
    this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerColor =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;

    return Column(
      children: [
        // Header: nama hari
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: headerColor,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 4),
        // Grid kalender
        ..._buildWeeks(context),
      ],
    );
  }

  List<Widget> _buildWeeks(BuildContext context) {
    final weeks = <Widget>[];
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
    final startWeekday = firstDayOfMonth.weekday % 7; // Minggu = 0

    // Hari pertama yang ditampilkan (bisa bulan sebelumnya)
    final startDate = firstDayOfMonth.subtract(Duration(days: startWeekday));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (int week = 0; week < 6; week++) {
      final weekDays = <Widget>[];
      bool hasCurrentMonthDay = false;

      for (int day = 0; day < 7; day++) {
        final date = startDate.add(Duration(days: week * 7 + day));
        final dateKey = DateTime(date.year, date.month, date.day);
        final isCurrentMonth = date.month == month.month;
        if (isCurrentMonth) hasCurrentMonthDay = true;

        final dayData = data[dateKey];
        final isSelected = selectedDate != null &&
            selectedDate!.year == date.year &&
            selectedDate!.month == date.month &&
            selectedDate!.day == date.day;

        weekDays.add(
          Expanded(
            child: CalendarDayCell(
              date: date,
              income: dayData?.income,
              expense: dayData?.expense,
              isToday: dateKey == today,
              isSelected: isSelected,
              isCurrentMonth: isCurrentMonth,
              onTap: () => onDateSelected?.call(date),
            ),
          ),
        );
      }

      // Skip week jika tidak ada hari di bulan ini
      if (!hasCurrentMonthDay && week > 0) break;

      weeks.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(children: weekDays),
        ),
      );
    }

    return weeks;
  }
}
