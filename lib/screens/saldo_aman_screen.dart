// lib/screens/saldo_aman_screen.dart
// Saldo Aman (Safe Balance) — Vibrant Trust Design System
// Daily status hero, bento grid, checkout tool, bills list, emergency mode.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/safe_balance_model.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/services/saldo_aman_service.dart';
import 'package:catat_uang/widgets/bottom_nav_with_fab.dart';
import 'package:catat_uang/screens/transaction_screen.dart';
import 'package:catat_uang/screens/dashboard_screen.dart';
import 'package:catat_uang/screens/statistics_screen.dart';
import 'package:catat_uang/screens/wallet_screen.dart';
import 'package:catat_uang/screens/settings_screen.dart';
import 'package:catat_uang/screens/saldo_aman_settings_screen.dart';

class SaldoAmanScreen extends StatefulWidget {
  const SaldoAmanScreen({super.key});

  @override
  State<SaldoAmanScreen> createState() => _SaldoAmanScreenState();
}

class _SaldoAmanScreenState extends State<SaldoAmanScreen> {
  late Box<SaldoAmanConfig> _configBox;
  late Box<Account> _accountsBox;
  bool _loading = true;

  // Cek Checkout state
  final _hargaController = TextEditingController();
  SaldoAmanStatus? _hasilCek;
  bool _sudahDicek = false;

  @override
  void initState() {
    super.initState();
    _configBox = Hive.box<SaldoAmanConfig>('saldo_aman');
    _accountsBox = Hive.box<Account>('accounts');
    _loadData();
  }

  @override
  void dispose() {
    _hargaController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Simulate brief load for Hive warmup
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) setState(() => _loading = false);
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

  void _cekCheckout() {
    final text = _hargaController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final harga = double.tryParse(text) ?? 0;

    if (harga <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masukkan harga barang yang valid.',
            style: TextStyle(fontFamily: 'Hanken Grotesk',),
          ),
          backgroundColor: AppTokens.statusCaution,
        ),
      );
      return;
    }

    final config = _config;
    final totalTagihan =
        SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
    final uangFleksibel = SaldoAmanService.hitungUangFleksibel(
        _totalSaldo, totalTagihan, config.targetTabungan);
    final hariTersisa =
        SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);
    final batasHarian =
        SaldoAmanService.hitungBatasHarian(uangFleksibel, hariTersisa);

    final hasil = SaldoAmanService.cekStatusBelanja(
        harga, uangFleksibel, hariTersisa, batasHarian);

    setState(() {
      _hasilCek = hasil;
      _sudahDicek = true;
    });
  }

  void _toggleTagihanDibayar(int index, bool value) {
    final config = _config;
    final newList = List<Tagihan>.from(config.tagihanWajib);
    newList[index] = newList[index].copyWith(sudahDibayar: value);
    setState(() {
      _configBox.put(config.id, config.copyWith(tagihanWajib: newList));
    });
  }

  void _deleteTagihan(int index) {
    final config = _config;
    final newList = List<Tagihan>.from(config.tagihanWajib);
    newList.removeAt(index);
    setState(() {
      _configBox.put(config.id, config.copyWith(tagihanWajib: newList));
    });
  }

  void _showTagihanDialog(int? index) {
    final config = _config;
    final isEdit = index != null;
    final existing = isEdit ? config.tagihanWajib[index!] : null;

    final namaController =
        TextEditingController(text: existing?.nama ?? '');
    final nominalController = TextEditingController(
      text: existing != null && existing.nominal > 0
          ? existing.nominal.toStringAsFixed(0)
          : '',
    );
    DateTime? tanggalJatuhTempo = existing?.tanggalJatuhTempo;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          title: Text(
            isEdit ? 'Edit Tagihan' : 'Tambah Tagihan',
            style: TextStyle(fontFamily: 'Sora',
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tagihan',
                    hintText: 'contoh: Sewa Tempat, Listrik',
                  ),
                ),
                const SizedBox(height: AppTokens.stackGap),
                TextField(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Nominal',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: AppTokens.stackGap),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tanggalJatuhTempo != null
                            ? 'Jatuh tempo: ${DateFormat('dd MMM yyyy', 'id_ID').format(tanggalJatuhTempo!)}'
                            : 'Jatuh tempo: tidak diset',
                        style: TextStyle(fontFamily: 'Hanken Grotesk',
                          fontSize: 13,
                          color: AppTokens.outline,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: tanggalJatuhTempo ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setDialogState(() => tanggalJatuhTempo = picked);
                        }
                      },
                      child: const Text('Pilih Tanggal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final nama = namaController.text.trim();
                final nominal = double.tryParse(nominalController.text) ?? 0;
                if (nama.isEmpty || nominal <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Isi nama dan nominal tagihan.',
                        style: TextStyle(fontFamily: 'Hanken Grotesk',),
                      ),
                      backgroundColor: AppTokens.statusCaution,
                    ),
                  );
                  return;
                }

                final tagihan = Tagihan(
                  id: existing?.id ??
                      DateTime.now().millisecondsSinceEpoch.toString(),
                  nama: nama,
                  nominal: nominal,
                  tanggalJatuhTempo: tanggalJatuhTempo,
                  sudahDibayar: existing?.sudahDibayar ?? false,
                );

                final newList = List<Tagihan>.from(config.tagihanWajib);
                if (isEdit) {
                  newList[index!] = tagihan;
                } else {
                  newList.add(tagihan);
                }

                setState(() {
                  _configBox.put(
                      config.id, config.copyWith(tagihanWajib: newList));
                });
                Navigator.pop(ctx);
              },
              child: Text(isEdit ? 'Simpan' : 'Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppTokens.backgroundFaint,
        appBar: AppBar(
          title: Text(
            'Catat Uang',
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTokens.primary,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppTokens.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTokens.backgroundFaint,
      appBar: AppBar(
        backgroundColor: AppTokens.surface,
        shadowColor: const Color(0xFF000000).withAlpha(15),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Catat Uang',
          style: TextStyle(fontFamily: 'Sora',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTokens.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppTokens.primary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SaldoAmanSettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTokens.primary,
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.containerMargin,
            vertical: AppTokens.stackGap,
          ),
          children: [
            // ─── 1. Daily Status Hero Card ───
            _buildDailyStatusHero(),
            const SizedBox(height: AppTokens.stackGap),

            // ─── 2. Bento Grid (2x2) ───
            _buildBentoGrid(),
            const SizedBox(height: AppTokens.stackGap),

            // ─── 3. Cek Checkout Tool ───
            _buildCekCheckoutTool(),
            const SizedBox(height: AppTokens.stackGap),

            // ─── 4. Bills List ───
            _buildBillsList(),
            const SizedBox(height: AppTokens.stackGap),

            // ─── 5. Emergency Mode Card ───
            _buildEmergencyModeCard(),
            const SizedBox(height: 100), // Bottom nav padding
          ],
        ),
      ),
      bottomNavigationBar: BottomNavWithFab(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const StatisticsScreen()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const WalletScreen()),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }
        },
        onFabTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TransactionScreen(initialType: 'pengeluaran'),
            ),
          );
        },
      ),
    );
  }

  // ─── 1. Daily Status Hero Card ───
  Widget _buildDailyStatusHero() {
    final config = _config;
    final totalTagihan =
        SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
    final uangFleksibel = SaldoAmanService.hitungUangFleksibel(
        _totalSaldo, totalTagihan, config.targetTabungan);
    final hariTersisa =
        SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);
    final batasHarian =
        SaldoAmanService.hitungBatasHarian(uangFleksibel, hariTersisa);

    final isAman = batasHarian >= 20000;
    final isHatiHati = batasHarian >= 10000 && batasHarian < 20000;

    final statusColor = isAman
        ? AppTokens.statusSafe
        : isHatiHati
            ? AppTokens.statusCaution
            : AppTokens.statusCritical;
    final statusLabel = isAman
        ? 'Aman'
        : isHatiHati
            ? 'Hati-hati'
            : 'Kritis';
    final statusIcon = isAman
        ? Icons.verified_rounded
        : isHatiHati
            ? Icons.info_outline_rounded
            : Icons.warning_amber_rounded;
    final statusIconPath = isAman
        ? 'assets/coffee/icons/status/status-aman.png'
        : isHatiHati
            ? 'assets/coffee/icons/status/status-hati-hati.png'
            : 'assets/coffee/icons/status/status-kritis.png';

    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: AppTokens.cardShadow,
        border: Border(
          top: BorderSide(color: statusColor, width: 4),
        ),
      ),
      child: Stack(
        children: [
          // Decorative blob
          Positioned(
            bottom: -30,
            right: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: statusColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(38),
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        statusIconPath,
                        width: 16,
                        height: 16,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(statusIcon, size: 16, color: statusColor),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Status: $statusLabel',
                        style: TextStyle(fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                          letterSpacing: 0.05,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Amount
                Text(
                  NumberFormat.currency(
                    locale: 'id_ID',
                    symbol: 'Rp',
                    decimalDigits: 0,
                  ).format(batasHarian > 0 ? batasHarian : 0),
                  style: AppTypography.displayFinancialMobile.copyWith(
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                // Subtitle
                Text(
                  'Jatah harian kamu hari ini',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    color: AppTokens.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 2. Bento Grid (2x2) ───
  Widget _buildBentoGrid() {
    final config = _config;
    final totalTagihan =
        SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
    final hariTersisa =
        SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);

    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left column
        Expanded(
          child: Column(
            children: [
              _buildBentoItem(
                icon: Icons.account_balance_wallet_rounded,
                iconColor: AppTokens.primary,
                iconBg: AppTokens.primaryFixed.withAlpha(100),
                label: 'Saldo Aktif',
                value: _formatShortCurrency(_totalSaldo),
              ),
              const SizedBox(height: AppTokens.stackGap),
              _buildBentoItem(
                icon: Icons.receipt_long_rounded,
                iconColor: AppTokens.statusCaution,
                iconBg: AppTokens.statusCaution.withAlpha(38),
                label: 'Tagihan',
                value: formatCurrency.format(totalTagihan),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTokens.stackGap),
        // Right column
        Expanded(
          child: Column(
            children: [
              _buildBentoItem(
                icon: Icons.calendar_today_rounded,
                iconColor: AppTokens.secondary,
                iconBg: AppTokens.secondaryContainer.withAlpha(128),
                label: 'Sisa Hari',
                value: '$hariTersisa Hari',
              ),
              const SizedBox(height: AppTokens.stackGap),
              _buildBentoItem(
                icon: Icons.savings_rounded,
                iconColor: AppTokens.primaryContainer,
                iconBg: AppTokens.primaryContainer.withAlpha(38),
                label: 'Tabungan',
                value: _formatShortCurrency(config.targetTabungan),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBentoItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.surfaceWhite,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withAlpha(10),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: AppTokens.stackGap),
          Text(
            label,
            style: TextStyle(fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTokens.outline,
              letterSpacing: 0.05,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTokens.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ─── 3. Cek Checkout Tool ───
  Widget _buildCekCheckoutTool() {
    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.primary.withAlpha(13), // ~5% opacity
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        border: Border.all(
          color: AppTokens.primary.withAlpha(26), // ~10% opacity
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTokens.primary.withAlpha(26),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.shopping_cart_checkout,
                  color: AppTokens.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppTokens.innerElementGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cek Checkout',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Masukkan harga barang untuk cek apakah aman dibeli.',
                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                        fontSize: 12,
                        color: AppTokens.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.stackGap),

          // Input row
          Row(
            children: [
              // Prefix
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTokens.surfaceContainerLow,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppTokens.radiusMd),
                    bottomLeft: Radius.circular(AppTokens.radiusMd),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Rp',
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurfaceVariant,
                  ),
                ),
              ),
              // Number input
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: TextField(
                    controller: _hargaController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _RupiahInputFormatter(),
                    ],
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: TextStyle(fontFamily: 'JetBrains Mono',
                        color: AppTokens.outlineVariant,
                        fontSize: 14,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      filled: true,
                      fillColor: AppTokens.surfaceWhite,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: TextStyle(fontFamily: 'JetBrains Mono',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.onSurface,
                    ),
                  ),
                ),
              ),
              // Cek button
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _cekCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTokens.primary,
                    foregroundColor: AppTokens.onPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(AppTokens.radiusMd),
                        bottomRight: Radius.circular(AppTokens.radiusMd),
                      ),
                    ),
                  ),
                  child: Text(
                    'Cek',
                    style: TextStyle(fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Result
          if (_sudahDicek && _hasilCek != null) ...[
            const SizedBox(height: AppTokens.stackGap),
            _buildCheckoutResult(_hasilCek!),
          ],
        ],
      ),
    );
  }

  Widget _buildCheckoutResult(SaldoAmanStatus status) {
    Color bgColor;
    Color textColor;
    IconData icon;

    switch (status.level) {
      case StatusLevel.aman:
        bgColor = AppTokens.statusSafe.withAlpha(26);
        textColor = AppTokens.statusSafe;
        icon = Icons.check_circle_rounded;
        break;
      case StatusLevel.pikirUlang:
        bgColor = AppTokens.statusCaution.withAlpha(26);
        textColor = AppTokens.statusCaution;
        icon = Icons.warning_amber_rounded;
        break;
      case StatusLevel.janganDulu:
        bgColor = AppTokens.statusCritical.withAlpha(26);
        textColor = AppTokens.statusCritical;
        icon = Icons.cancel_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 24),
          const SizedBox(width: AppTokens.innerElementGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.message,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  status.detail,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 12,
                    color: textColor.withAlpha(180),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 4. Bills List ───
  Widget _buildBillsList() {
    final config = _config;
    final tagihan = config.tagihanWajib;
    final unpaidCount = tagihan.where((t) => !t.sudahDibayar).length;

    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Tagihan Bulan Ini',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.onSurface,
                  ),
                ),
                if (unpaidCount > 0) ...[
                  const SizedBox(width: AppTokens.innerElementGap),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTokens.statusCaution.withAlpha(38),
                      borderRadius:
                          BorderRadius.circular(AppTokens.radiusFull),
                    ),
                    child: Text(
                      '$unpaidCount',
                      style: TextStyle(fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.statusCaution,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: AppTokens.stackGap),

        // Bill items
        if (tagihan.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTokens.surfaceWhite,
              borderRadius: BorderRadius.circular(AppTokens.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF000000).withAlpha(10),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 40,
                  color: AppTokens.outlineVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Belum ada tagihan',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    color: AppTokens.outline,
                  ),
                ),
              ],
            ),
          )
        else
          ...List.generate(tagihan.length, (i) {
            final t = tagihan[i];
            final borderColor =
                t.sudahDibayar ? AppTokens.statusSafe : AppTokens.statusCaution;

            return Padding(
              padding: EdgeInsets.only(
                bottom: i < tagihan.length - 1 ? AppTokens.innerElementGap : 0,
              ),
              child: GestureDetector(
                onTap: () => _toggleTagihanDibayar(i, !t.sudahDibayar),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTokens.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withAlpha(10),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border(
                      left: BorderSide(color: borderColor, width: 4),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Bill info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.nama,
                              style: TextStyle(fontFamily: 'Hanken Grotesk',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: t.sudahDibayar
                                    ? AppTokens.outline
                                    : AppTokens.onSurface,
                                decoration: t.sudahDibayar
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (t.tanggalJatuhTempo != null) ...[
                                  Icon(
                                    Icons.event_rounded,
                                    size: 14,
                                    color: AppTokens.outline,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy', 'id_ID')
                                        .format(t.tanggalJatuhTempo!),
                                    style: TextStyle(fontFamily: 'JetBrains Mono',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppTokens.outline,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Text(
                                  formatCurrency.format(t.nominal),
                                  style: TextStyle(fontFamily: 'Sora',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: t.sudahDibayar
                                        ? AppTokens.outline
                                        : AppTokens.onSurface,
                                    decoration: t.sudahDibayar
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Badge + actions
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: t.sudahDibayar
                                  ? AppTokens.statusSafe.withAlpha(26)
                                  : AppTokens.statusCaution.withAlpha(26),
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusFull,
                              ),
                            ),
                            child: Text(
                              t.sudahDibayar ? 'Lunas' : 'Belum Lunas',
                              style: TextStyle(fontFamily: 'JetBrains Mono',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: t.sudahDibayar
                                    ? AppTokens.statusSafe
                                    : AppTokens.statusCaution,
                                letterSpacing: 0.05,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert_rounded,
                              size: 18,
                              color: AppTokens.outline,
                            ),
                            onSelected: (val) {
                              if (val == 'edit') _showTagihanDialog(i);
                              if (val == 'delete') _deleteTagihan(i);
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    const Icon(Icons.edit_outlined, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Edit',
                                      style: TextStyle(fontFamily: 'Hanken Grotesk',),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline_rounded,
                                        size: 18, color: AppTokens.statusCritical),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Hapus',
                                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                                        color: AppTokens.statusCritical,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

        const SizedBox(height: AppTokens.stackGap),

        // Add new bill button (dashed)
        GestureDetector(
          onTap: () => _showTagihanDialog(null),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              border: Border.all(
                color: AppTokens.primary.withAlpha(77),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: AppTokens.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tambah Tagihan Baru',
                  style: TextStyle(fontFamily: 'Sora',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── 5. Emergency Mode Card ───
  Widget _buildEmergencyModeCard() {
    final config = _config;
    final totalTagihan =
        SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
    final uangFleksibel = SaldoAmanService.hitungUangFleksibel(
        _totalSaldo, totalTagihan, config.targetTabungan);
    final hariTersisa =
        SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);
    final batasHarian =
        SaldoAmanService.hitungBatasHarian(uangFleksibel, hariTersisa);
    final isDarurat =
        SaldoAmanService.isModeDarurat(batasHarian, hariTersisa);

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: AppTokens.errorContainer,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTokens.error.withAlpha(26),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppTokens.error,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppTokens.innerElementGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mode Darurat',
                      style: TextStyle(fontFamily: 'Sora',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDarurat
                          ? 'Mode darurat aktif karena jatah harian di bawah batas aman.'
                          : 'Aktifkan mode ini untuk memprioritaskan kebutuhan pokok saat dana terbatas.',
                      style: TextStyle(fontFamily: 'Hanken Grotesk',
                        fontSize: 12,
                        color: AppTokens.onErrorContainer.withAlpha(180),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.stackGap),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: isDarurat
                  ? null
                  : () => _showEmergencyPlanDialog(uangFleksibel, hariTersisa),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTokens.onErrorContainer,
                foregroundColor: AppTokens.onPrimary,
                disabledBackgroundColor: AppTokens.onErrorContainer.withAlpha(100),
                disabledForegroundColor: AppTokens.onPrimary.withAlpha(150),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
              ),
              child: Text(
                isDarurat ? 'Mode Darurat Aktif' : 'Aktifkan Mode',
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEmergencyPlanDialog(double uangFleksibel, int hariTersisa) {
    final perHari = hariTersisa > 0 ? uangFleksibel / hariTersisa : 0.0;
    final formatRupiah = SaldoAmanService.formatRupiah;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        title: Row(
          children: [
            const Icon(Icons.shield_rounded, color: AppTokens.statusCaution, size: 24),
            const SizedBox(width: 8),
            Text(
              'Rencana Bertahan',
              style: TextStyle(fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                color: AppTokens.onSurface,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Info ringkas
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTokens.statusCaution.withAlpha(26),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Text(
                  'Kamu punya Rp${formatRupiah(uangFleksibel)} untuk $hariTersisa hari ke depan. '
                  'Itu sekitar Rp${formatRupiah(perHari)}/hari. Tenang, kita atur bareng-bareng.',
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    color: AppTokens.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Prioritaskan
              Text(
                '✅ Prioritaskan',
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.statusSafe,
                ),
              ),
              const SizedBox(height: 8),
              _emergencyItem('Makan', '${formatRupiah(perHari * 0.5)}/hari', Icons.restaurant_rounded),
              _emergencyItem('Transport', '${formatRupiah(perHari * 0.3)}/hari', Icons.directions_bus_rounded),
              _emergencyItem('Operasional', 'Listrik, pulsa, dll', Icons.bolt_rounded),
              const SizedBox(height: 16),

              // Tunda
              Text(
                '⏸️ Tunda Dulu',
                style: TextStyle(fontFamily: 'Sora',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.statusCaution,
                ),
              ),
              const SizedBox(height: 8),
              _emergencyItem('Nongkrong', 'Bisa diganti di rumah', Icons.coffee_rounded),
              _emergencyItem('Belanja Online', 'Tahan dulu minggu ini', Icons.shopping_bag_rounded),
              _emergencyItem('Upgrade Peralatan', 'Tunggu bulan depan', Icons.upgrade_rounded),
              const SizedBox(height: 16),

              // Pesan supportif
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTokens.primaryFixed.withAlpha(60),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Row(
                  children: [
                    const Text('💪', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ini sementara saja. Dengan mengatur prioritas, kamu bisa melewati fase ini. Semangat!',
                        style: TextStyle(fontFamily: 'Hanken Grotesk',
                          fontSize: 13,
                          color: AppTokens.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Show confirmation snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Mode darurat aktif. Kamu bisa melewati ini! 💪',
                    style: TextStyle(fontFamily: 'Hanken Grotesk'),
                  ),
                  backgroundColor: AppTokens.statusSafe,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTokens.statusCaution,
              foregroundColor: AppTokens.onPrimary,
            ),
            child: Text('Aktifkan'),
          ),
        ],
      ),
    );
  }

  Widget _emergencyItem(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTokens.outline),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontFamily: 'Hanken Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    color: AppTokens.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ───
  String _formatShortCurrency(double amount) {
    if (amount >= 1000000) {
      return 'Rp${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return 'Rp${(amount / 1000).toStringAsFixed(0)}K';
    }
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }
}

/// Input formatter for Rupiah (dot as thousands separator).
class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();

    final number = int.parse(digits);
    final formatted = NumberFormat('#,##0', 'id_ID').format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
