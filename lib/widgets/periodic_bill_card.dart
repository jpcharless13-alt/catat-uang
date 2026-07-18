// lib/widgets/periodic_bill_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/safe_balance_model.dart';

/// Card tagihan dengan countdown dan status.
class PeriodicBillCard extends StatelessWidget {
  final Tagihan tagihan;
  final VoidCallback onTap;
  final VoidCallback? onTogglePaid;

  const PeriodicBillCard({
    super.key,
    required this.tagihan,
    required this.onTap,
    this.onTogglePaid,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final now = DateTime.now();
    final daysUntilDue = tagihan.tanggalJatuhTempo != null
        ? tagihan.tanggalJatuhTempo!.difference(now).inDays
        : null;

    final isOverdue = daysUntilDue != null && daysUntilDue < 0;
    final isDueSoon = daysUntilDue != null && daysUntilDue >= 0 && daysUntilDue <= 3;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Status indicator
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tagihan.sudahDibayar
                      ? Colors.green.shade50
                      : isOverdue
                          ? Colors.red.shade50
                          : isDueSoon
                              ? Colors.orange.shade50
                              : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  tagihan.sudahDibayar
                      ? Icons.check_circle
                      : isOverdue
                          ? Icons.warning
                          : Icons.receipt_long,
                  color: tagihan.sudahDibayar
                      ? Colors.green
                      : isOverdue
                          ? Colors.red
                          : isDueSoon
                              ? Colors.orange
                              : Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tagihan.nama,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: tagihan.sudahDibayar
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatCurrency.format(tagihan.nominal),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              // Countdown / Status
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (tagihan.sudahDibayar)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Lunas',
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.green,
                            fontWeight: FontWeight.bold),
                      ),
                    )
                  else if (daysUntilDue != null) ...[
                    Text(
                      daysUntilDue > 0
                          ? '${daysUntilDue}h'
                          : daysUntilDue == 0
                              ? 'Hari ini'
                              : 'Telat ${-daysUntilDue}h',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isOverdue
                            ? Colors.red
                            : isDueSoon
                                ? Colors.orange
                                : Colors.blue,
                      ),
                    ),
                    if (tagihan.tanggalJatuhTempo != null)
                      Text(
                        DateFormat('d MMM').format(tagihan.tanggalJatuhTempo!),
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                  ],
                  const SizedBox(height: 4),
                  if (onTogglePaid != null && !tagihan.sudahDibayar)
                    GestureDetector(
                      onTap: onTogglePaid,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Bayar',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
