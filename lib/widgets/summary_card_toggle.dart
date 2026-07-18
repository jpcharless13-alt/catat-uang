// lib/widgets/summary_card_toggle.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Tipe view pada summary card.
enum SummaryViewType { total, income, expense }

/// Card ringkasan yang bisa di-tap ganti view: Total → Income → Expense.
class SummaryCardToggle extends StatefulWidget {
  final double totalIncome;
  final double totalExpense;

  const SummaryCardToggle({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  State<SummaryCardToggle> createState() => _SummaryCardToggleState();
}

class _SummaryCardToggleState extends State<SummaryCardToggle>
    with SingleTickerProviderStateMixin {
  SummaryViewType _currentView = SummaryViewType.total;
  late AnimationController _animController;
  Tween<double>? _currentTween;
  double _displayValue = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animController.addListener(() {
      if (_currentTween != null) {
        setState(() {
          _displayValue = _currentTween!.evaluate(
            CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
          );
        });
      }
    });
    _updateDisplayValue(animate: false);
  }

  @override
  void didUpdateWidget(SummaryCardToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.totalIncome != widget.totalIncome ||
        oldWidget.totalExpense != widget.totalExpense) {
      _updateDisplayValue(animate: true);
    }
  }

  void _updateDisplayValue({bool animate = true}) {
    final newValue = _getViewValue();
    if (animate) {
      _currentTween = Tween<double>(begin: _displayValue, end: newValue);
      _animController.reset();
      _animController.forward();
    } else {
      setState(() {
        _displayValue = newValue;
      });
    }
  }

  double _getViewValue() {
    switch (_currentView) {
      case SummaryViewType.total:
        return widget.totalIncome - widget.totalExpense;
      case SummaryViewType.income:
        return widget.totalIncome;
      case SummaryViewType.expense:
        return widget.totalExpense;
    }
  }

  Color _getViewColor() {
    switch (_currentView) {
      case SummaryViewType.total:
        return AppTheme.primaryLight;
      case SummaryViewType.income:
        return AppTheme.incomeLight;
      case SummaryViewType.expense:
        return AppTheme.expenseLight;
    }
  }

  IconData _getViewIcon() {
    switch (_currentView) {
      case SummaryViewType.total:
        return Icons.account_balance_wallet_rounded;
      case SummaryViewType.income:
        return Icons.arrow_downward_rounded;
      case SummaryViewType.expense:
        return Icons.arrow_upward_rounded;
    }
  }

  String _getViewLabel() {
    switch (_currentView) {
      case SummaryViewType.total:
        return 'Total';
      case SummaryViewType.income:
        return 'Pemasukan';
      case SummaryViewType.expense:
        return 'Pengeluaran';
    }
  }

  void _toggleView() {
    setState(() {
      switch (_currentView) {
        case SummaryViewType.total:
          _currentView = SummaryViewType.income;
          break;
        case SummaryViewType.income:
          _currentView = SummaryViewType.expense;
          break;
        case SummaryViewType.expense:
          _currentView = SummaryViewType.total;
          break;
      }
    });
    _updateDisplayValue(animate: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final color = _getViewColor();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: _toggleView,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withAlpha(isDark ? 60 : 30),
              color.withAlpha(isDark ? 30 : 10),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withAlpha(isDark ? 80 : 40),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_getViewIcon(), color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  _getViewLabel(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              formatCurrency.format(_displayValue),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            // Mini indicator dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDot(SummaryViewType.total),
                const SizedBox(width: 6),
                _buildDot(SummaryViewType.income),
                const SizedBox(width: 6),
                _buildDot(SummaryViewType.expense),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(SummaryViewType type) {
    final isActive = _currentView == type;
    Color dotColor;
    switch (type) {
      case SummaryViewType.total:
        dotColor = AppTheme.primaryLight;
        break;
      case SummaryViewType.income:
        dotColor = AppTheme.incomeLight;
        break;
      case SummaryViewType.expense:
        dotColor = AppTheme.expenseLight;
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isActive ? 16 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? dotColor : dotColor.withAlpha(60),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
