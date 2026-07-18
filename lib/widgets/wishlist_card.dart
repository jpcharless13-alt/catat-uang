// lib/widgets/wishlist_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/wishlist_model.dart';
import '../services/saldo_aman_service.dart';
import '../services/api_service.dart';
import '../screens/wishlist_screen.dart';

/// Card wishlist untuk integrasi dengan Saldo Aman.
/// "Kamu mau beli [X] seharga Rp[Y]. Saldo Aman bilang: butuh [Z] hari lagi."
class WishlistCard extends StatefulWidget {
  const WishlistCard({super.key});

  @override
  State<WishlistCard> createState() => _WishlistCardState();
}

class _WishlistCardState extends State<WishlistCard> {
  List<Wishlist> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    try {
      final response = await ApiService.getWishlist();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        _items = data
            .map((json) => Wishlist.fromJson(json))
            .where((w) => w.status == 'wanted')
            .toList();
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _items.isEmpty) return const SizedBox.shrink();

    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Ambil 1 wishlist teratas
    final topItem = _items.first;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.purple.shade50,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const WishlistScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.card_giftcard, color: Colors.purple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Wishlist',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${topItem.nama} — ${formatCurrency.format(topItem.targetHarga ?? 0)}',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_items.length > 1)
                      Text(
                        '+${_items.length - 1} item lainnya',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.purple),
            ],
          ),
        ),
      ),
    );
  }
}
