// lib/screens/financial_goals_screen.dart
// Tabungan Goals — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/models/goal_record_model.dart';
import 'package:catat_uang/screens/add_edit_goal_screen.dart';
import 'package:catat_uang/screens/add_goal_record_screen.dart';
import 'package:catat_uang/services/api_service.dart';

class FinancialGoalsScreen extends StatefulWidget {
  final List<FinancialGoal>? goals;
  final Function(List<FinancialGoal>)? onUpdate;

  const FinancialGoalsScreen({
    super.key,
    this.goals,
    this.onUpdate,
  });

  @override
  State<FinancialGoalsScreen> createState() => _FinancialGoalsScreenState();
}

class _FinancialGoalsScreenState extends State<FinancialGoalsScreen> {
  late Box<FinancialGoal> _goalBox;
  late Box<GoalRecord> _recordBox;

  @override
  void initState() {
    super.initState();
    _goalBox = Hive.box<FinancialGoal>('goals');
    _recordBox = Hive.box<GoalRecord>('goal_records');
  }

  // ─── Helpers ───

  String _fmtCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _fmtCompact(double amount) {
    if (amount >= 1e9) return 'Rp ${(amount / 1e9).toStringAsFixed(1)}M';
    if (amount >= 1e6) return 'Rp ${(amount / 1e6).toStringAsFixed(1)}jt';
    if (amount >= 1e3) return 'Rp ${(amount / 1e3).toStringAsFixed(0)}rb';
    return _fmtCurrency(amount);
  }

  /// Total dana terkumpul across all goals.
  double get _totalTerkumpul {
    return _goalBox.values.fold(0.0, (sum, g) => sum + g.danaTerkumpul);
  }

  /// Sum of goal_records created this month.
  double get _addedThisMonth {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    return _recordBox.values
        .where((r) => !r.createdAt.isBefore(start) && !r.createdAt.isAfter(end))
        .fold(0.0, (sum, r) => sum + r.nominal);
  }

  /// Remaining amount for a goal.
  double _remaining(FinancialGoal goal) {
    return (goal.targetNominal - goal.danaTerkumpul).clamp(0, double.infinity);
  }

  /// Progress 0..1.
  double _progress(FinancialGoal goal) {
    if (goal.targetNominal <= 0) return 0;
    return (goal.danaTerkumpul / goal.targetNominal).clamp(0.0, 1.0);
  }

  /// Progress bar color based on percentage.
  Color _progressColor(double pct) {
    if (pct < 0.7) return AppTokens.statusSafe;
    if (pct < 0.9) return AppTokens.statusCaution;
    return AppTokens.statusCritical;
  }

  /// Icon for goal by name heuristic.
  Widget _goalIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('rumah') || n.contains('home')) return Icon(Icons.home_rounded, color: AppTokens.primary, size: 22);
    if (n.contains('mobil') || n.contains('motor') || n.contains('kendaraan')) {
      return Icon(Icons.directions_car_rounded, color: AppTokens.primary, size: 22);
    }
    if (n.contains('liburan') || n.contains('travel') || n.contains('wisata')) {
      return Icon(Icons.flight_rounded, color: AppTokens.primary, size: 22);
    }
    if (n.contains('pendidikan') || n.contains('kuliah') || n.contains('sekolah')) {
      return Icon(Icons.school_rounded, color: AppTokens.primary, size: 22);
    }
    if (n.contains('nikah') || n.contains('wedding')) return Icon(Icons.favorite_rounded, color: AppTokens.primary, size: 22);
    if (n.contains('darurat') || n.contains('emergency')) {
      return Icon(Icons.shield_rounded, color: AppTokens.primary, size: 22);
    }
    if (n.contains('gadget') || n.contains('laptop') || n.contains('hp')) {
      return Icon(Icons.devices_rounded, color: AppTokens.primary, size: 22);
    }
    return Image.asset('assets/coffee/icons/akun/tabungan.png', width: 22, height: 22);
  }

  /// Deadline label text.
  String _deadlineLabel(DateTime target) {
    final diff = target.difference(DateTime.now()).inDays;
    if (diff < 0) return 'Terlewat';
    if (diff == 0) return 'Hari ini';
    if (diff <= 30) return '$diff hari lagi';
    final months = (diff / 30).floor();
    if (months < 12) return '$months bulan lagi';
    final years = (months / 12).floor();
    final remMonths = months % 12;
    if (remMonths == 0) return '$years tahun lagi';
    return '$years thn $remMonths bln lagi';
  }

  // ─── Navigation ───

  Future<void> _navigateToAddEdit({FinancialGoal? goal}) async {
    final result = await Navigator.of(context).push<FinancialGoal>(
      MaterialPageRoute(builder: (_) => AddEditGoalScreen(goal: goal)),
    );
    if (result == null) return;

    final data = {
      'id': result.id,
      'namaTujuan': result.namaTujuan,
      'targetNominal': result.targetNominal,
      'danaTerkumpul': result.danaTerkumpul,
      'targetTanggal': result.targetTanggal.toIso8601String(),
      if (result.deskripsiTujuan != null) 'deskripsiTujuan': result.deskripsiTujuan,
      if (result.prioritas != null) 'prioritas': result.prioritas,
      'displayHome': result.displayHome,
    };

    await _goalBox.put(result.id, result);
    if (goal == null) {
      await ApiService.createGoal(data);
    } else {
      await ApiService.updateGoal(result.id, data);
    }

    setState(() {});
    widget.onUpdate?.call(_goalBox.values.toList());

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tujuan ${result.namaTujuan} berhasil ${goal == null ? 'ditambahkan' : 'diperbarui'}.',
        ),
        backgroundColor: AppTokens.statusSafe,
      ),
    );
  }

  Future<void> _navigateToAddRecord(String goalId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddGoalRecordScreen(goalId: goalId)),
    );
    // Reload — records may have changed goal.danaTerkumpul via API sync
    setState(() {});
  }

  // ─── Build ───

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        widget.onUpdate?.call(_goalBox.values.toList());
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppTokens.surface,
        appBar: AppBar(
          title: Text(
            'Catat Uang',
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTokens.primary,
            ),
          ),
          backgroundColor: AppTokens.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shadowColor: const Color(0xFF000000).withAlpha(15),
        ),
        body: ValueListenableBuilder<Box<FinancialGoal>>(
          valueListenable: _goalBox.listenable(),
          builder: (context, box, _) {
            final goals = box.values.toList()
              ..sort((a, b) => b.targetTanggal.compareTo(a.targetTanggal));
            return _buildBody(goals, isWide);
          },
        ),
      ),
    );
  }

  Widget _buildBody(List<FinancialGoal> goals, bool isWide) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.containerMargin,
        vertical: AppTokens.stackGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Page Header ───
          Row(
            children: [
              Image.asset(
                'assets/coffee/icons/fitur/fitur-goal.png',
                width: 24,
                height: 24,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.savings_rounded, size: 24, color: AppTokens.primary),
              ),
              const SizedBox(width: 8),
              Text(
                'Saving Goals',
                style: AppTypography.displayFinancialMobile.copyWith(
                  color: AppTokens.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pantau progres tabunganmu untuk setiap target.',
            style: AppTypography.bodyMd.copyWith(
              color: AppTokens.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Total Savings Summary Card ───
          _buildSummaryCard(),
          const SizedBox(height: AppTokens.sectionGap),

          // ─── Goals Grid ───
          if (goals.isEmpty)
            _buildEmptyState()
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final crossCount = isWide ? 2 : 1;
                return Wrap(
                  spacing: AppTokens.stackGap,
                  runSpacing: AppTokens.stackGap,
                  children: [
                    ...goals.map((g) => SizedBox(
                          width: crossCount == 1
                              ? constraints.maxWidth
                              : (constraints.maxWidth - AppTokens.stackGap) / 2,
                          child: _buildGoalCard(g),
                        )),
                    // ─── Tambah Goal Baru card ───
                    SizedBox(
                      width: crossCount == 1
                          ? constraints.maxWidth
                          : (constraints.maxWidth - AppTokens.stackGap) / 2,
                      child: _buildAddGoalCard(),
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: AppTokens.sectionGap),
        ],
      ),
    );
  }

  // ─── Summary Card ───

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Stack(
        children: [
          // Watermark icon
          Positioned(
            right: -8,
            bottom: -8,
            child: Icon(
              Icons.savings_rounded,
              size: 100,
              color: AppTokens.primary.withAlpha(20),
            ),
          ),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Terkumpul',
                style: AppTypography.labelMono.copyWith(
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTokens.innerElementGap),
              Text(
                _fmtCurrency(_totalTerkumpul),
                style: AppTypography.displayFinancialMobile.copyWith(
                  color: AppTokens.onSurface,
                ),
              ),
              const SizedBox(height: AppTokens.innerElementGap),
              // Badge: +Rp X bulan ini
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTokens.statusSafe.withAlpha(25),
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                child: Text(
                  '+${_fmtCompact(_addedThisMonth)} bulan ini',
                  style: AppTypography.labelMono.copyWith(
                    color: AppTokens.statusSafe,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Goal Card ───

  Widget _buildGoalCard(FinancialGoal goal) {
    final pct = _progress(goal);
    final pctDisplay = (pct * 100).toStringAsFixed(0);
    final barColor = _progressColor(pct);
    final remaining = _remaining(goal);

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
          // ─── Top row: icon circle + name + deadline ───
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTokens.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: _goalIcon(goal.namaTujuan),
              ),
              const SizedBox(width: AppTokens.innerElementGap + 4),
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

          // ─── Amount / Target ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _fmtCurrency(goal.danaTerkumpul),
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.onSurface,
                ),
              ),
              Text(
                '/ ${_fmtCurrency(goal.targetNominal)}',
                style: AppTypography.labelMono.copyWith(
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.innerElementGap),

          // ─── Progress bar ───
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: barColor.withAlpha(30),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: AppTokens.innerElementGap),

          // ─── Percentage + remaining ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$pctDisplay%',
                style: AppTypography.labelMono.copyWith(
                  color: barColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Sisa ${_fmtCompact(remaining)}',
                style: AppTypography.labelMono.copyWith(
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.stackGap),

          // ─── Tambah Setoran button ───
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => _navigateToAddRecord(goal.id),
              style: TextButton.styleFrom(
                backgroundColor: AppTokens.surfaceContainerLow,
                foregroundColor: AppTokens.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                textStyle: TextStyle(fontFamily: 'Sora',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Tambah Setoran'),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Add Goal Card (dashed border) ───

  Widget _buildAddGoalCard() {
    return GestureDetector(
      onTap: () => _navigateToAddEdit(),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          border: Border.all(
            color: AppTokens.outlineVariant,
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: AppTokens.outlineVariant,
            radius: AppTokens.radiusLg,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTokens.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppTokens.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppTokens.innerElementGap),
                Text(
                  'Tambah Saving Goal',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Empty state ───

  Widget _buildEmptyState() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              Icon(
                Icons.savings_outlined,
                size: 64,
                color: AppTokens.outlineVariant,
              ),
              const SizedBox(height: AppTokens.stackGap),
              Text(
                'Belum ada saving goals.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppTokens.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Buat target pertamamu untuk mulai menabung!',
                style: AppTypography.labelMono.copyWith(
                  color: AppTokens.outline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.stackGap),
        _buildAddGoalCard(),
      ],
    );
  }
}

// ─── Dashed Border Painter ───

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 8.0;
    const dashSpace = 6.0;
    final rrect = RRect.fromLTRBR(0, 0, size.width, size.height, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, end > metric.length ? metric.length : end),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color || radius != oldDelegate.radius;
  }
}
