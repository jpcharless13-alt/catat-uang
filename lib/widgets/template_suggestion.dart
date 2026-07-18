// lib/widgets/template_suggestion.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/template_prediction_service.dart';

/// Widget yang tampil di atas form transaksi untuk suggest template.
/// "Seperti biasa?" indicator.
class TemplateSuggestionWidget extends StatefulWidget {
  final ValueChanged<TemplateSuggestion> onApply;

  const TemplateSuggestionWidget({super.key, required this.onApply});

  @override
  State<TemplateSuggestionWidget> createState() => _TemplateSuggestionState();
}

class _TemplateSuggestionState extends State<TemplateSuggestionWidget> {
  TemplateSuggestion? _suggestion;
  List<TemplateSuggestion> _suggestions = [];
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  void _loadSuggestions() {
    final suggestions = TemplatePredictionService.getMultipleSuggestions();
    if (suggestions.isNotEmpty) {
      setState(() {
        _suggestions = suggestions;
        _suggestion = suggestions.first;
      });
    }
  }

  void _apply(TemplateSuggestion suggestion) {
    widget.onApply(TemplateSuggestion(
      kategori: suggestion.kategori,
      nominal: suggestion.nominal,
      deskripsi: suggestion.deskripsi,
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed || _suggestions.isEmpty) return const SizedBox.shrink();

    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.indigo.shade50],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 0),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.blue, size: 18),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Seperti biasa?',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _dismissed = true),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          ..._suggestions.take(3).map((s) => _buildSuggestionItem(
              s, formatCurrency)),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildSuggestionItem(
      TemplateSuggestion s, NumberFormat formatCurrency) {
    final confidenceColor = s.confidence == 'high'
        ? Colors.green
        : s.confidence == 'medium'
            ? Colors.orange
            : Colors.grey;

    return InkWell(
      onTap: () => _apply(s),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: confidenceColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.deskripsi?.isNotEmpty == true
                        ? s.deskripsi!
                        : s.kategori,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${s.kategori} • ${formatCurrency.format(s.nominal)}',
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Pakai',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
