// lib/screens/wishlist_screen.dart
// Wishlist — Vibrant Trust Design System

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/wishlist_model.dart';
import 'package:catat_uang/models/safe_balance_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/services/saldo_aman_service.dart';
import 'package:catat_uang/services/api_service.dart';
import 'package:catat_uang/screens/add_edit_wishlist_screen.dart';
import 'package:catat_uang/widgets/status_badge.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late Box<Wishlist> _wishlistBox;
  late Box<SaldoAmanConfig> _configBox;
  late Box<Account> _accountsBox;
  bool _isLoading = true;
  String _filter = 'all'; // 'all', 'wanted', 'bought', 'cancelled'

  @override
  void initState() {
    super.initState();
    _wishlistBox = Hive.box<Wishlist>('wishlists');
    _configBox = Hive.box<SaldoAmanConfig>('saldo_aman');
    _accountsBox = Hive.box<Account>('accounts');
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getWishlist();
      if (response['success'] == true) {
        final List<dynamic> data = response['data']['data'] ?? [];
        final items = data.map((json) => Wishlist.fromJson(json)).toList();
        // Sync to Hive
        for (final item in items) {
          await _wishlistBox.put(item.id, item);
        }
      }
    } catch (_) {
      // Use local Hive data
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // ─── Helpers ───

  String _fmtCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  SaldoAmanConfig get _config {
    if (_configBox.isNotEmpty) return _configBox.values.first;
    return SaldoAmanConfig.empty();
  }

  double get _totalSaldo {
    return _accountsBox.values
        .where((a) => a.isActive)
        .fold(0.0, (sum, a) => sum + a.saldoSaatIni);
  }

  /// Jumlah hari yang dibutuhkan untuk nabung item ini agar saldo tetap aman.
  int _hariNabung(double harga) {
    final config = _config;
    final totalSaldo = _totalSaldo;
    final totalTagihan =
        SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
    final uangFleksibel = SaldoAmanService.hitungUangFleksibel(
        totalSaldo, totalTagihan, config.targetTabungan);
    final hariTersisa =
        SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);
    final batasHarian =
        SaldoAmanService.hitungBatasHarian(uangFleksibel, hariTersisa);

    if (batasHarian <= 0) return 999;
    return (harga / batasHarian).ceil();
  }

  List<Wishlist> get _filteredItems {
    final items = _wishlistBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_filter == 'all') return items;
    return items.where((w) => w.status == _filter).toList();
  }

  // ─── Navigation ───

  Future<void> _navigateToAddEdit({Wishlist? item}) async {
    final result = await Navigator.of(context).push<Wishlist>(
      MaterialPageRoute(
        builder: (_) => AddEditWishlistScreen(wishlist: item),
      ),
    );
    if (result != null) _loadWishlist();
  }

  void _markAsBought(Wishlist item) async {
    final response = await ApiService.markWishlistBought(item.id);
    if (response['success'] == true) {
      final updated = item.copyWith(
        status: 'bought',
        updatedAt: DateTime.now(),
      );
      await _wishlistBox.put(item.id, updated);
      _loadWishlist();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.nama} ditandai sudah dibeli!'),
            backgroundColor: AppTokens.statusSafe,
          ),
        );
      }
    }
  }

  void _deleteItem(Wishlist item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Wishlist?'),
        content: Text('Yakin hapus "${item.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ApiService.deleteWishlist(item.id);
      await _wishlistBox.delete(item.id);
      _loadWishlist();
    }
  }

  void _openLink(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ─── Build ───

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.background,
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
      body: ValueListenableBuilder<Box<Wishlist>>(
        valueListenable: _wishlistBox.listenable(),
        builder: (context, box, _) {
          return _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildBody();
        },
      ),
    );
  }

  Widget _buildBody() {
    final items = _filteredItems;
    final isWide = MediaQuery.of(context).size.width > 600;

    return RefreshIndicator(
      onRefresh: _loadWishlist,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                  'assets/coffee/icons/fitur/fitur-wishlist.png',
                  width: 24,
                  height: 24,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.card_giftcard_rounded, size: 24, color: AppTokens.primary),
                ),
                const SizedBox(width: 8),
                Text(
                  'Wishlist Kamu \u{1F3AF}',
                  style: AppTypography.displayFinancialMobile.copyWith(
                    color: AppTokens.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Daftar barang yang kamu incar. Pantau progresnya di sini.',
              style: AppTypography.bodyMd.copyWith(
                color: AppTokens.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTokens.stackGap),

            // ─── Filter Chips ───
            _buildFilterChips(),
            const SizedBox(height: AppTokens.stackGap),

            // ─── Saldo Aman Insight ───
            if (_filter == 'wanted' || _filter == 'all')
              _buildSaldoAmanInsight(items),
            if (_filter == 'wanted' || _filter == 'all')
              const SizedBox(height: AppTokens.sectionGap),

            // ─── Wishlist Grid ───
            if (items.isEmpty)
              _buildEmptyState()
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossCount = isWide ? 2 : 1;
                  return Wrap(
                    spacing: AppTokens.stackGap,
                    runSpacing: AppTokens.stackGap,
                    children: [
                      ...items.map((item) => SizedBox(
                            width: crossCount == 1
                                ? constraints.maxWidth
                                : (constraints.maxWidth - AppTokens.stackGap) / 2,
                            child: _buildWishlistItemCard(item),
                          )),
                      // ─── Tambah Wishlist card ───
                      SizedBox(
                        width: crossCount == 1
                            ? constraints.maxWidth
                            : (constraints.maxWidth - AppTokens.stackGap) / 2,
                        child: _buildAddWishlistCard(),
                      ),
                    ],
                  );
                },
              ),
            const SizedBox(height: AppTokens.sectionGap),
          ],
        ),
      ),
    );
  }

  // ─── Filter Chips ───

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip('all', 'Semua', Icons.list_rounded),
          const SizedBox(width: 8),
          _filterChip('wanted', 'Mau Dibeli', Icons.shopping_cart_outlined),
          const SizedBox(width: 8),
          _filterChip('bought', 'Sudah Dibeli', Icons.check_circle_outline),
          const SizedBox(width: 8),
          _filterChip('cancelled', 'Batal', Icons.cancel_outlined),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label, IconData icon) {
    final isSelected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTokens.primary : AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          border: Border.all(
            color: isSelected ? AppTokens.primary : AppTokens.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color:
                    isSelected ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Saldo Aman Glass-Card Insight ───

  Widget _buildSaldoAmanInsight(List<Wishlist> items) {
    final wantedItems = items.where((w) => w.status == 'wanted').toList();
    if (wantedItems.isEmpty) return const SizedBox.shrink();

    // Ambil item pertama untuk insight
    final topItem = wantedItems.first;
    final harga = topItem.targetHarga ?? 0;
    final hari = harga > 0 ? _hariNabung(harga) : 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTokens.primary.withAlpha(20),
            AppTokens.primaryFixed.withAlpha(30),
          ],
        ),
        border: Border.all(
          color: AppTokens.primary.withAlpha(40),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTokens.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: const Icon(
              Icons.monitor_heart_rounded,
              color: AppTokens.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppTokens.stackGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saldo Aman',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kamu mau beli ${topItem.nama}${harga > 0 ? '. Butuh $hari hari lagi nabung biar saldo tetap AMAN.' : ''}',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppTokens.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Wishlist Item Card ───

  Widget _buildWishlistItemCard(Wishlist item) {
    final isBought = item.status == 'bought';
    final isCancelled = item.status == 'cancelled';
    final harga = item.targetHarga ?? 0;
    final hari = harga > 0 ? _hariNabung(harga) : 0;

    // Status badge mapping
    String badgeLabel;
    String badgeStatus;
    IconData badgeIcon;
    if (isBought) {
      badgeLabel = 'Sudah Dibeli';
      badgeStatus = 'safe';
      badgeIcon = Icons.check_circle_rounded;
    } else if (isCancelled) {
      badgeLabel = 'Batal';
      badgeStatus = 'critical';
      badgeIcon = Icons.cancel_rounded;
    } else {
      badgeLabel = 'On Progress';
      badgeStatus = 'caution';
      badgeIcon = Icons.hourglass_top_rounded;
    }

    // Progress: wanted items show nabung progress; bought = 100%
    double progress = 0;
    if (isBought) {
      progress = 1.0;
    } else if (hari > 0 && !isCancelled) {
      // Estimated daily saving progress (simplified: show days ratio)
      progress = 0.0; // No collected field — start from 0
    }

    return GestureDetector(
      onTap: () => _navigateToAddEdit(item: item),
      onLongPress: () => _deleteItem(item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          boxShadow: AppTokens.cardShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.cardPadding),
          child: Opacity(
            opacity: isBought ? 0.80 : 1.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Badge + Actions ───
                Row(
                  children: [
                    StatusBadge(
                      text: badgeLabel,
                      status: badgeStatus == 'safe'
                          ? StatusType.safe
                          : badgeStatus == 'caution'
                              ? StatusType.caution
                              : StatusType.critical,
                      icon: badgeIcon,
                    ),
                    const Spacer(),
                    if (item.linkUrl != null && item.linkUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () => _openLink(item.linkUrl),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTokens.surfaceContainer,
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusDefault),
                          ),
                          child: const Icon(
                            Icons.link_rounded,
                            size: 16,
                            color: AppTokens.primary,
                          ),
                        ),
                      ),
                    if (!isBought && !isCancelled) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => _markAsBought(item),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTokens.statusSafe.withAlpha(20),
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusDefault),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: AppTokens.statusSafe,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: AppTokens.stackGap),

                // ─── Name + Price ───
                Text(
                  item.nama,
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurface,
                    decoration:
                        isBought ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (harga > 0)
                  Text(
                    _fmtCurrency(harga),
                    style: AppTypography.displayFinancialMobile.copyWith(
                      fontSize: 22,
                      color: AppTokens.onSurface,
                      decoration:
                          isBought ? TextDecoration.lineThrough : null,
                    ),
                  ),

                // ─── Deskripsi ───
                if (item.deskripsi != null && item.deskripsi!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.deskripsi!,
                    style: TextStyle(fontFamily: 'Hanken Grotesk',
                      fontSize: 13,
                      color: AppTokens.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: AppTokens.stackGap),

                // ─── Progress Bar ───
                if (!isCancelled) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                    child: SizedBox(
                      height: 8,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              Container(
                                width: constraints.maxWidth,
                                decoration: BoxDecoration(
                                  color: AppTokens.surfaceContainer,
                                  borderRadius: BorderRadius.circular(
                                      AppTokens.radiusFull),
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                width: constraints.maxWidth * progress,
                                decoration: BoxDecoration(
                                  color: isBought
                                      ? AppTokens.statusSafe
                                      : AppTokens.statusCaution,
                                  borderRadius: BorderRadius.circular(
                                      AppTokens.radiusFull),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isBought ? '100%' : '0%',
                        style: TextStyle(fontFamily: 'Sora',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isBought
                              ? AppTokens.statusSafe
                              : AppTokens.statusCaution,
                        ),
                      ),
                      if (!isBought && hari > 0)
                        Text(
                          '~$hari hari nabung',
                          style: AppTypography.labelMono.copyWith(
                            color: AppTokens.onSurfaceVariant,
                          ),
                        ),
                      if (isBought)
                        Text(
                          'Tercapai!',
                          style: AppTypography.labelMono.copyWith(
                            color: AppTokens.statusSafe,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Tambah Wishlist Card (dashed border) ───

  Widget _buildAddWishlistCard() {
    return GestureDetector(
      onTap: () => _navigateToAddEdit(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          border: Border.all(
            color: AppTokens.outlineVariant,
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTokens.primary.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppTokens.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppTokens.stackGap),
            Text(
              'Tambah Wishlist',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTokens.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ───

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(
              Icons.card_giftcard_rounded,
              size: 72,
              color: AppTokens.outlineVariant,
            ),
            const SizedBox(height: AppTokens.stackGap),
            Text(
              _filter == 'all'
                  ? 'Belum ada wishlist.\nTekan + untuk menambah.'
                  : 'Tidak ada item.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 16,
                color: AppTokens.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
