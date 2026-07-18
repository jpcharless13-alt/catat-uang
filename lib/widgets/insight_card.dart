// lib/widgets/insight_card.dart

import 'package:flutter/material.dart';
import '../models/persona_model.dart';
import '../services/persona_service.dart';
import '../utils/app_theme.dart';

/// Card besar untuk menampilkan AI insight harian di home screen.
class InsightCard extends StatefulWidget {
  const InsightCard({super.key});

  @override
  State<InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<InsightCard> {
  DailyInsight? _insight;
  bool _loading = true;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _loadInsight();
  }

  Future<void> _loadInsight() async {
    setState(() => _loading = true);
    final insight = await PersonaService.getInsightHarian();
    if (mounted) {
      setState(() {
        _insight = insight;
        _loading = false;
      });
    }
  }

  Future<void> _refreshInsight() async {
    setState(() => _loading = true);
    final insight = await PersonaService.refreshInsight();
    if (mounted) {
      setState(() {
        _insight = insight;
        _loading = false;
      });
    }
  }

  Color _getPersonaColor(String persona) {
    switch (persona) {
      case 'genz':
        return AppTokens.primary;
      case 'ayah':
        return AppTokens.secondary;
      case 'ibu':
        return AppTokens.tertiary;
      default:
        return AppTokens.primary;
    }
  }

  String _getPersonaEmoji(String persona) {
    switch (persona) {
      case 'genz':
        return '👾';
      case 'ayah':
        return '👨';
      case 'ibu':
        return '👩';
      default:
        return '💡';
    }
  }

  String _getPersonaLabel(String persona) {
    switch (persona) {
      case 'genz':
        return 'Gen Z';
      case 'ayah':
        return 'Ayah';
      case 'ibu':
        return 'Ibu';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: const Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Menyiapkan insight harian...'),
            ],
          ),
        ),
      );
    }

    if (_insight == null) {
      return const SizedBox.shrink();
    }

    final color = _getPersonaColor(_insight!.persona);
    final emoji = _getPersonaEmoji(_insight!.persona);
    final label = _getPersonaLabel(_insight!.persona);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () {
          setState(() {
            _expanded = !_expanded;
          });
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.08),
                color.withOpacity(0.03),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 8),
                  Image.asset(
                    'assets/coffee/icons/fitur/fitur-insight.png',
                    width: 24,
                    height: 24,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.auto_awesome, size: 24, color: AppTokens.outline),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Insight Harian',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.outline,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _insight!.moodEmoji,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Refresh button
                  IconButton(
                    icon: Icon(
                      Icons.refresh,
                      size: 20,
                      color: AppTokens.outlineVariant,
                    ),
                    onPressed: _refreshInsight,
                    tooltip: 'Refresh insight',
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Insight text
              Text(
                _insight!.insight,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTokens.onSurfaceVariant,
                  height: 1.5,
                ),
              ),

              // Action button (jika ada dan expanded)
              if (_expanded && _insight!.action != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_forward, size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _insight!.action!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Expand indicator
              const SizedBox(height: 8),
              Center(
                child: Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 20,
                  color: AppTokens.outlineVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
