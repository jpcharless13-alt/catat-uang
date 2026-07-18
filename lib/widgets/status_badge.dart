// lib/widgets/status_badge.dart

import 'package:flutter/material.dart';
import 'package:catat_uang/utils/app_theme.dart';

/// Tipe status untuk badge.
enum StatusType { safe, caution, critical }

/// Pill-shaped badge untuk menampilkan status (safe / caution / critical).
///
/// Background: warna status @ 15% opacity.
/// Text: warna status @ 100%, JetBrains Mono (labelMono).
/// Rounded-full, optional leading icon.
class StatusBadge extends StatelessWidget {
  final String text;
  final StatusType status;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.text,
    required this.status,
    this.icon,
  });

  /// Factory dari string status agar mudah dipanggil dari data model.
  factory StatusBadge.fromString({
    required String text,
    required String status,
    IconData? icon,
  }) {
    final type = switch (status.toLowerCase()) {
      'safe' || 'aman' => StatusType.safe,
      'caution' || 'waspada' || 'hati-hati' => StatusType.caution,
      'critical' || 'kritis' || 'bahaya' => StatusType.critical,
      _ => StatusType.safe,
    };
    return StatusBadge(text: text, status: type, icon: icon);
  }

  Color get _statusColor => switch (status) {
    StatusType.safe => AppTokens.statusSafe,
    StatusType.caution => AppTokens.statusCaution,
    StatusType.critical => AppTokens.statusCritical,
  };

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(fontFamily: 'JetBrains Mono',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.5,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
