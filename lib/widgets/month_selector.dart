// lib/widgets/month_selector.dart

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../utils/app_theme.dart';

/// Centered month selector with chevron navigation and tap-to-pick.
///
/// Layout: `< [Month Year] >`
/// - Chevrons shift month by -1/+1 with rounded-full hover background.
/// - Tapping the month label opens a Material date picker.
class MonthSelector extends StatefulWidget {
  const MonthSelector({
    super.key,
    required this.currentMonth,
    required this.onMonthChanged,
  });

  final DateTime currentMonth;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  State<MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<MonthSelector> {
  bool _localeReady = false;

  @override
  void initState() {
    super.initState();
    _initLocale();
  }

  Future<void> _initLocale() async {
    await initializeDateFormatting('id_ID', null);
    if (mounted) setState(() => _localeReady = true);
  }

  String get _monthLabel {
    if (!_localeReady) return '';
    return DateFormat.yMMMM('id_ID').format(widget.currentMonth);
  }

  void _shiftMonth(int delta) {
    final next = DateTime(
      widget.currentMonth.year,
      widget.currentMonth.month + delta,
      1,
    );
    widget.onMonthChanged(next);
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.currentMonth,
      firstDate: DateTime(2020, 1),
      lastDate: DateTime(2035, 12),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      final normalized = DateTime(picked.year, picked.month, 1);
      widget.onMonthChanged(normalized);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ChevronButton(
          icon: Icons.chevron_left_rounded,
          onTap: () => _shiftMonth(-1),
          tooltip: 'Bulan sebelumnya',
        ),
        const SizedBox(width: AppTokens.innerElementGap),
        GestureDetector(
          onTap: _pickMonth,
          child: Text(
            _monthLabel,
            style: AppTypography.headlineMd.copyWith(
              color: AppTokens.onSurface,
            ),
          ),
        ),
        const SizedBox(width: AppTokens.innerElementGap),
        _ChevronButton(
          icon: Icons.chevron_right_rounded,
          onTap: () => _shiftMonth(1),
          tooltip: 'Bulan berikutnya',
        ),
      ],
    );
  }
}

/// Rounded-full chevron button with MaterialState hover background.
class _ChevronButton extends StatefulWidget {
  const _ChevronButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  State<_ChevronButton> createState() => _ChevronButtonState();
}

class _ChevronButtonState extends State<_ChevronButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _hovered
                ? AppTokens.surfaceContainerHigh
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            size: 24,
            color: AppTokens.onSurfaceVariant,
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: button);
    }
    return button;
  }
}
