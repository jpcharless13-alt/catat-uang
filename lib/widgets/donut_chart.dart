// lib/widgets/donut_chart.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// A single colored segment of the donut chart.
class DonutSegment {
  final String name;
  final double value;
  final Color color;

  const DonutSegment({
    required this.name,
    required this.value,
    required this.color,
  });
}

/// Multi-segment donut/ring chart with center label and legend.
///
/// Uses [AppTokens] colors, [AppTypography] text styles, and
/// [TextStyle] for the center amount display.
class DonutChart extends StatefulWidget {
  /// Colored segments drawn clockwise from 12-o'clock.
  final List<DonutSegment> segments;

  /// Small mono label above the center amount (e.g. "Total Saldo").
  final String totalLabel;

  /// Large bold amount shown in the donut hole.
  final String totalAmount;

  /// Outer diameter of the ring. Defaults to 200.
  final double size;

  /// Ring thickness as a fraction of [size]. Defaults to 0.18.
  final double thicknessFraction;

  /// Duration of the sweep-in animation. Defaults to 900 ms.
  final Duration animationDuration;

  const DonutChart({
    super.key,
    required this.segments,
    required this.totalLabel,
    required this.totalAmount,
    this.size = 200,
    this.thicknessFraction = 0.18,
    this.animationDuration = const Duration(milliseconds: 900),
  });

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _anim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(DonutChart old) {
    super.didUpdateWidget(old);
    if (!_segmentsEqual(old.segments, widget.segments)) {
      _controller
        ..reset()
        ..forward();
    }
  }

  bool _segmentsEqual(List<DonutSegment> a, List<DonutSegment> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].name != b[i].name ||
          a[i].value != b[i].value ||
          a[i].color != b[i].color) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ─── helpers ───

  double get _total =>
      widget.segments.fold<double>(0, (sum, s) => sum + s.value);

  bool get _isEmpty => _total == 0 || widget.segments.isEmpty;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? AppTokens.outline : AppTokens.onSurfaceVariant;
    final amountColor =
        isDark ? AppTokens.inverseOnSurface : AppTokens.onSurface;
    final emptyColor =
        isDark ? AppTokens.surfaceContainerHigh : AppTokens.surfaceContainer;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Ring ──
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _anim,
            builder: (context, _) {
              return CustomPaint(
                painter: DonutChartPainter(
                  segments: widget.segments,
                  total: _total,
                  emptyColor: emptyColor,
                  progress: _anim.value,
                  thicknessFraction: widget.thicknessFraction,
                ),
                child: _buildCenter(amountColor, labelColor),
              );
            },
          ),
        ),

        const SizedBox(height: AppTokens.stackGap),

        // ── Legend ──
        if (!_isEmpty) _buildLegend(isDark),
      ],
    );
  }

  Widget _buildCenter(Color amountColor, Color labelColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.totalLabel,
          style: AppTypography.labelMono.copyWith(color: labelColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          widget.totalAmount,
          style: AppTypography.headlineLg.copyWith(
            color: amountColor,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildLegend(bool isDark) {
    final textColor =
        isDark ? AppTokens.inverseOnSurface : AppTokens.onSurface;
    final subColor =
        isDark ? AppTokens.outline : AppTokens.onSurfaceVariant;

    return Wrap(
      spacing: AppTokens.stackGap,
      runSpacing: AppTokens.innerElementGap,
      alignment: WrapAlignment.center,
      children: widget.segments.map((seg) {
        final pct = _total > 0
            ? (seg.value / _total * 100).toStringAsFixed(1)
            : '0.0';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: seg.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              seg.name,
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$pct%',
              style: TextStyle(fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: subColor,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

/// Paints the multi-segment donut ring.
///
/// Public so it can be used standalone in [CustomPaint] without the
/// full [DonutChart] wrapper.
class DonutChartPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double total;
  final Color emptyColor;
  final double progress; // 0..1 animation value
  final double thicknessFraction;

  DonutChartPainter({
    required this.segments,
    required this.total,
    required this.emptyColor,
    this.progress = 1.0,
    this.thicknessFraction = 0.18,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * thicknessFraction;
    final innerRadius = radius - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: innerRadius);
    const startAngle = -math.pi / 2; // 12 o'clock

    // ── Background ring (empty state / gap filler) ──
    final bgPaint = Paint()
      ..color = emptyColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    canvas.drawCircle(center, innerRadius, bgPaint);

    if (total == 0 || segments.isEmpty) return;

    // ── Colored segments ──
    // Small gap between segments (in radians) for the "SVG-like" split look.
    const gap = 0.03;
    final totalGap = gap * segments.length;
    final availableAngle = (2 * math.pi - totalGap) * progress;

    var sweepStart = startAngle;
    for (final seg in segments) {
      final fraction = seg.value / total;
      final sweep = availableAngle * fraction;

      final segPaint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, sweepStart, sweep, false, segPaint);
      sweepStart += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(DonutChartPainter old) {
    return old.progress != progress ||
        old.total != total ||
        old.emptyColor != emptyColor ||
        old.thicknessFraction != thicknessFraction ||
        !_segmentListEqual(old.segments, segments);
  }

  bool _segmentListEqual(List<DonutSegment> a, List<DonutSegment> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].value != b[i].value || a[i].color != b[i].color) return false;
    }
    return true;
  }
}
