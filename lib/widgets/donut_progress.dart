// lib/widgets/donut_progress.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Donut progress chart untuk budget progress.
/// Warna: hijau (<70%), kuning (70-90%), merah (>90%).
class DonutProgress extends StatefulWidget {
  final double percentage; // 0-100
  final double size;
  final String? centerText;
  final String? bottomText;
  final Color? color;

  const DonutProgress({
    super.key,
    required this.percentage,
    this.size = 80,
    this.centerText,
    this.bottomText,
    this.color,
  });

  @override
  State<DonutProgress> createState() => _DonutProgressState();
}

class _DonutProgressState extends State<DonutProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _anim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void didUpdateWidget(DonutProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percentage != widget.percentage) {
      _animController.reset();
      _animController.forward();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _getColor(double percent) {
    if (widget.color != null) return widget.color!;
    if (percent < 70) return AppTheme.incomeLight; // Hijau
    if (percent < 90) return AppTheme.warningLight; // Kuning
    return AppTheme.expenseLight; // Merah
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percent = widget.percentage.clamp(0, 100).toDouble();
    final color = _getColor(percent);
    final bgColor = isDark ? AppTheme.dividerDark : AppTheme.dividerLight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _anim,
            builder: (context, child) {
              return CustomPaint(
                painter: _DonutPainter(
                  percentage: percent * _anim.value,
                  color: color,
                  bgColor: bgColor,
                ),
                child: Center(
                  child: Text(
                    widget.centerText ?? '${percent.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: widget.size * 0.18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.bottomText != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.bottomText!,
            style: TextStyle(
              fontSize: 11,
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double percentage;
  final Color color;
  final Color bgColor;

  _DonutPainter({
    required this.percentage,
    required this.color,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * 0.12;

    // Background circle
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (percentage / 100) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.color != color;
  }
}
