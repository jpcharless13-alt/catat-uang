// lib/screens/transaction_screen.dart
// Add Transaction Screen — Vibrant Trust Design System
// Full-screen form with calculator keypad, category grid, and detail inputs.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'package:catat_uang/utils/app_theme.dart';
import 'package:catat_uang/models/account_model.dart';
import 'package:catat_uang/models/book_model.dart';
import 'package:catat_uang/models/category_model.dart';
import 'package:catat_uang/models/transaction_model.dart';

/// Layar untuk menambah transaksi baru.
/// Di-push dari halaman utama, tanpa bottom nav.
class TransactionScreen extends StatefulWidget {
  /// Tipe transaksi awal: 'pengeluaran', 'pemasukan', 'transfer'.
  final String? initialType;

  /// Transaksi yang akan diedit (opsional, null = tambah baru).
  final Transaction? transaction;

  const TransactionScreen({
    super.key,
    this.initialType,
    this.transaction,
  });

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen>
    with SingleTickerProviderStateMixin {
  // ─── State ───
  late String _selectedType;
  String _amountString = '0';
  Category? _selectedCategory;
  String? _selectedAccountId;
  String? _selectedBookId;
  final _catatanController = TextEditingController();
  List<String> _tags = [];

  late AnimationController _cursorController;
  late Animation<double> _cursorOpacity;

  final _formatCurrency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: '',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? 'pengeluaran';

    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _cursorOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _cursorController, curve: Curves.easeInOut),
    );

    // Pre-fill for edit mode
    final t = widget.transaction;
    if (t != null) {
      _selectedType = t.type;
      _amountString = t.nominal.toInt().toString();
      _catatanController.text = t.deskripsi;
      _tags = List<String>.from(t.tags ?? []);
      _selectedAccountId = t.type == 'pemasukan' ? t.toAccountId : t.fromAccountId;

      // Find matching category
      final box = Hive.box<Category>('categories');
      final match = box.values.where((c) => c.namaKategori == t.kategori);
      if (match.isNotEmpty) _selectedCategory = match.first;
    }
  }

  @override
  void dispose() {
    _cursorController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  // ─── Keypad Handlers ───

  void _onKeypadTap(String key) {
    setState(() {
      switch (key) {
        case 'C':
          _amountString = '0';
          break;
        case 'backspace':
          if (_amountString.length > 1) {
            _amountString =
                _amountString.substring(0, _amountString.length - 1);
          } else {
            _amountString = '0';
          }
          break;
        case '000':
          if (_amountString == '0') return;
          if (_amountString.replaceAll('.', '').length + 3 <= 15) {
            _amountString = '${_amountString}000';
          }
          break;
        case '0':
          if (_amountString != '0') {
            if (_amountString.replaceAll('.', '').length < 15) {
              _amountString = '${_amountString}0';
            }
          }
          break;
        default:
          if (_amountString == '0') {
            _amountString = key;
          } else {
            if (_amountString.replaceAll('.', '').length < 15) {
              _amountString = '$_amountString$key';
            }
          }
      }
    });
  }

  double _parsedAmount() {
    return double.tryParse(_amountString.replaceAll('.', '')) ?? 0.0;
  }

  String _formattedAmount() {
    final value = _parsedAmount();
    if (value == 0) return '0';
    return _formatCurrency.format(value).replaceAll(',', '.');
  }

  // ─── Date Picker (from calendar key) ───

  Future<void> _onCalendarTap() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tanggal: ${DateFormat('d MMMM yyyy', 'id_ID').format(picked)}',
            style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 14),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ─── Submit ───

  Future<void> _onSubmit() async {
    final amount = _parsedAmount();
    debugPrint('TX_SAVE_STEP_01 button pressed, amount=$amount');
    if (amount <= 0) {
      debugPrint('TX_SAVE_FAILED STEP:01 ERROR:amount<=0');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Masukkan nominal yang valid',
            style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 14),
          ),
          backgroundColor: AppTokens.statusCritical,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final transaction = (widget.transaction ?? Transaction.empty()).copyWith(
      id: widget.transaction?.id ?? const Uuid().v4(),
      type: _selectedType,
      kategori: _selectedCategory?.namaKategori ??
          (_selectedType == 'transfer' ? 'Transfer' : ''),
      nominal: amount,
      deskripsi: _catatanController.text.trim(),
      timestamp: widget.transaction?.timestamp ?? DateTime.now(),
      tags: _tags,
      fromAccountId: _selectedType == 'pengeluaran' || _selectedType == 'transfer'
          ? _selectedAccountId
          : null,
      toAccountId: _selectedType == 'pemasukan' || _selectedType == 'transfer'
          ? _selectedAccountId
          : null,
    );

    debugPrint('TX_SAVE_STEP_02 type=${transaction.type}');
    debugPrint('TX_SAVE_STEP_03 kategori=${transaction.kategori}');
    debugPrint('TX_SAVE_STEP_04 amount=${transaction.nominal}');
    debugPrint('TX_SAVE_STEP_05 fromAccountId=${transaction.fromAccountId}');
    debugPrint('TX_SAVE_STEP_06 toAccountId=${transaction.toAccountId}');

    // Save to Hive directly so all callers benefit
    final box = Hive.box<Transaction>('transactions');
    final countBefore = box.length;
    debugPrint('TX_SAVE_STEP_07 hive box opened, countBefore=$countBefore');

    if (widget.transaction != null) {
      // Editing: find existing key and update
      dynamic existingKey;
      for (final k in box.keys) {
        if (box.get(k)?.id == widget.transaction!.id) {
          existingKey = k;
          break;
        }
      }
      if (existingKey != null) {
        await box.put(existingKey, transaction);
      } else {
        await box.add(transaction);
      }
      // Reverse old transaction's effect on account balance
      _reverseAccountBalance(widget.transaction!);
    } else {
      // Creating new
      await box.add(transaction);
    }

    final countAfter = box.length;
    debugPrint('TX_SAVE_STEP_08 hive saved, countAfter=$countAfter');

    // Verify read-back
    final lastTx = box.values.last;
    debugPrint('TX_SAVE_STEP_09 read-back: id=${lastTx.id}, nominal=${lastTx.nominal}, kategori=${lastTx.kategori}');

    // Apply transaction effect on account balance
    _applyAccountBalance(transaction);
    debugPrint('TX_SAVE_STEP_10 account balance updated');

    debugPrint('TX_SAVE_STEP_11 navigating pop');
    Navigator.of(context).pop(transaction);
  }

  /// Apply transaction effect on account balance
  /// Find account key by account ID
  dynamic _findAccountKey(Box<Account> box, String accountId) {
    for (final k in box.keys) {
      if (box.get(k)?.id == accountId) return k;
    }
    return null;
  }

  /// Apply transaction effect on account balance
  void _applyAccountBalance(Transaction t) {
    final accountBox = Hive.box<Account>('accounts');
    debugPrint('TX_BALANCE apply: type=${t.type}, from=${t.fromAccountId}, to=${t.toAccountId}, nominal=${t.nominal}');
    
    if (t.type == 'pengeluaran' && t.fromAccountId != null) {
      final key = _findAccountKey(accountBox, t.fromAccountId!);
      debugPrint('TX_BALANCE found key=$key');
      if (key != null) {
        final acc = accountBox.get(key)!;
        debugPrint('TX_BALANCE old saldo=${acc.saldoSaatIni}');
        final updated = acc.copyWith(saldoSaatIni: acc.saldoSaatIni - t.nominal);
        accountBox.put(key, updated);
        debugPrint('TX_BALANCE new saldo=${updated.saldoSaatIni}');
      }
    } else if (t.type == 'pemasukan' && t.toAccountId != null) {
      final key = _findAccountKey(accountBox, t.toAccountId!);
      if (key != null) {
        final acc = accountBox.get(key)!;
        final updated = acc.copyWith(saldoSaatIni: acc.saldoSaatIni + t.nominal);
        accountBox.put(key, updated);
      }
    }
  }

  /// Reverse old transaction's effect on account balance (for edits)
  void _reverseAccountBalance(Transaction t) {
    final accountBox = Hive.box<Account>('accounts');
    
    if (t.type == 'pengeluaran' && t.fromAccountId != null) {
      final key = _findAccountKey(accountBox, t.fromAccountId!);
      if (key != null) {
        final acc = accountBox.get(key)!;
        final updated = acc.copyWith(saldoSaatIni: acc.saldoSaatIni + t.nominal);
        accountBox.put(key, updated);
      }
    } else if (t.type == 'pemasukan' && t.toAccountId != null) {
      final key = _findAccountKey(accountBox, t.toAccountId!);
      if (key != null) {
        final acc = accountBox.get(key)!;
        final updated = acc.copyWith(saldoSaatIni: acc.saldoSaatIni - t.nominal);
        accountBox.put(key, updated);
      }
    }
  }

  // ─── Icon Mapping (Coffee Theme PNG) ───

  static String _getCategoryIconPath(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'fastfood':
      case 'fast_food':
      case 'makanan':
        return 'assets/coffee/icons/kategori/makanan.png';
      case 'minuman':
      case 'kopi':
      case 'cafe':
        return 'assets/coffee/icons/kategori/kopi-minuman.png';
      case 'bahan_baku':
      case 'bahanbaku':
      case 'bahan baku':
        return 'assets/coffee/icons/kategori/bahan-baku.png';
      case 'directions_car':
      case 'car':
      case 'transportasi':
        return 'assets/coffee/icons/kategori/transportasi.png';
      case 'nongkrong':
      case 'hangout':
        return 'assets/coffee/icons/kategori/nongkrong.png';
      case 'shopping_bag':
      case 'belanja':
      case 'belanja_online':
      case 'belanja online':
        return 'assets/coffee/icons/kategori/belanja-online.png';
      case 'receipt':
      case 'tagihan':
        return 'assets/coffee/icons/kategori/tagihan.png';
      case 'entertainment':
      case 'hiburan':
        return 'assets/coffee/icons/kategori/hiburan.png';
      case 'health':
      case 'kesehatan':
        return 'assets/coffee/icons/kategori/kesehatan.png';
      case 'omzet':
      case 'pemasukan':
      case 'income':
        return 'assets/coffee/icons/kategori/omzet.png';
      default:
        return 'assets/coffee/icons/kategori/kopi-minuman.png';
    }
  }

  static Color _getCategoryColor(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'fastfood':
      case 'fast_food':
      case 'makanan':
        return const Color(0xFFF97316);
      case 'directions_car':
      case 'car':
      case 'transportasi':
        return const Color(0xFF3B82F6);
      case 'shopping_bag':
      case 'belanja':
        return const Color(0xFFEC4899);
      case 'home':
      case 'rumah':
        return const Color(0xFFA16207);
      case 'receipt':
      case 'tagihan':
        return const Color(0xFF14B8A6);
      case 'work':
      case 'pekerjaan':
        return const Color(0xFF6366F1);
      case 'school':
      case 'pendidikan':
        return const Color(0xFF8B5CF6);
      case 'health':
      case 'kesehatan':
        return const Color(0xFFEF4444);
      case 'savings':
      case 'tabungan':
        return const Color(0xFF10B981);
      default:
        return AppTokens.outline;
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppTokens.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            // 1. Type Toggle
            _buildTypeToggle(),

            const SizedBox(height: 20),

            // 2. Calculator Card
            _buildCalculatorCard(),

            const SizedBox(height: 24),

            // 3. Category Grid
            _buildCategorySection(),

            const SizedBox(height: 24),

            // 4. Transaction Details Form
            _buildTransactionDetails(),

            const SizedBox(height: 24),
          ],
        ),
      ),
      persistentFooterButtons: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FilledButton(
            onPressed: _onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.primary,
              foregroundColor: AppTokens.onPrimary,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              ),
              textStyle: TextStyle(fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Simpan Transaksi'),
          ),
        ),
      ],
    );
  }

  // ─── 1. Type Toggle ───

  Widget _buildTypeToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTokens.surfaceVariant.withAlpha(60),
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
        child: Row(
          children: [
            _buildTypeButton('Pengeluaran', 'pengeluaran', AppTokens.statusCritical),
            _buildTypeButton('Pemasukan', 'pemasukan', AppTokens.statusSafe),
            _buildTypeButton('Transfer', 'transfer', AppTokens.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton(String label, String type, Color activeColor) {
    final isActive = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedType = type;
          if (type == 'transfer') {
            _selectedCategory = null;
          }
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withAlpha(60),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppTokens.onPrimary : AppTokens.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── 2. Calculator Card ───

  Widget _buildCalculatorCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTokens.surfaceWhite,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withAlpha(10),
              blurRadius: 24,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildAmountDisplay(),
            const SizedBox(height: 24),
            _buildKeypad(),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountDisplay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // "Amount" label
        Text(
          'Amount',
          style: AppTypography.labelMono.copyWith(
            color: AppTokens.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        // Rp + amount + cursor
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Rp',
              style: TextStyle(fontFamily: 'Sora',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTokens.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _formattedAmount(),
                style: AppTypography.displayFinancialMobile.copyWith(
                  color: AppTokens.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Animated cursor pulse
            AnimatedBuilder(
              animation: _cursorOpacity,
              builder: (context, child) {
                return Opacity(
                  opacity: _cursorOpacity.value,
                  child: Container(
                    width: 3,
                    height: 32,
                    margin: const EdgeInsets.only(left: 2, bottom: 4),
                    decoration: BoxDecoration(
                      color: AppTokens.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKeypad() {
    final numberBg = AppTokens.surfaceContainerLow;
    final actionBg = AppTokens.surfaceVariant;

    // Row 1: C, backspace, calendar
    // Rows 2-5: number grid + right column (check spanning 4 rows)
    return Column(
      children: [
        // ── Row 1: C, ⌫, 📅 ──
        Row(
          children: [
            _buildKeypadButton('C', bgColor: actionBg, onTap: () => _onKeypadTap('C')),
            _buildKeypadButton('⌫', bgColor: actionBg, onTap: () => _onKeypadTap('backspace')),
            _buildKeypadButton('📅', bgColor: actionBg, onTap: _onCalendarTap),
            const SizedBox(width: 10), // spacer for 4th column
          ],
        ),
        const SizedBox(height: 10),

        // ── Rows 2-5: 3 columns (numbers) + 1 tall column (check) ──
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Number columns (3/4 width)
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  // Row 2: 7, 8, 9
                  Row(
                    children: [
                      _buildKeypadButton('7', bgColor: numberBg, onTap: () => _onKeypadTap('7')),
                      _buildKeypadButton('8', bgColor: numberBg, onTap: () => _onKeypadTap('8')),
                      _buildKeypadButton('9', bgColor: numberBg, onTap: () => _onKeypadTap('9')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Row 3: 4, 5, 6
                  Row(
                    children: [
                      _buildKeypadButton('4', bgColor: numberBg, onTap: () => _onKeypadTap('4')),
                      _buildKeypadButton('5', bgColor: numberBg, onTap: () => _onKeypadTap('5')),
                      _buildKeypadButton('6', bgColor: numberBg, onTap: () => _onKeypadTap('6')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Row 4: 1, 2, 3
                  Row(
                    children: [
                      _buildKeypadButton('1', bgColor: numberBg, onTap: () => _onKeypadTap('1')),
                      _buildKeypadButton('2', bgColor: numberBg, onTap: () => _onKeypadTap('2')),
                      _buildKeypadButton('3', bgColor: numberBg, onTap: () => _onKeypadTap('3')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Row 5: 000, 0
                  Row(
                    children: [
                      _buildKeypadButton('000', bgColor: numberBg, onTap: () => _onKeypadTap('000')),
                      _buildKeypadButton('0', bgColor: numberBg, onTap: () => _onKeypadTap('0')),
                      // Empty 3rd slot
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: const SizedBox(height: 56),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Check button — spans all 4 number rows
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 56 * 4 + 10 * 3, // 4 rows + 3 gaps
                child: Material(
                  color: AppTokens.primary,
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                  elevation: 2,
                  shadowColor: AppTokens.primary.withAlpha(80),
                  child: InkWell(
                    onTap: _onSubmit,
                    borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                    child: const Center(
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: AppTokens.onPrimary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds a single keypad button sized to fill 1/3 of the number area.
  Widget _buildKeypadButton(
    String label, {
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SizedBox(
          height: 56,
          child: Material(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppTokens.radiusXl),
              child: Center(
                child: label.length > 1 && !label.startsWith('📅')
                    ? Text(
                        label,
                        style: TextStyle(fontFamily: 'Sora',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.onSurface,
                        ),
                      )
                    : label.startsWith('📅')
                        ? const Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                            color: AppTokens.onSurface,
                          )
                        : Text(
                            label,
                            style: TextStyle(fontFamily: 'Sora',
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: label == 'C'
                                  ? AppTokens.onSurfaceVariant
                                  : AppTokens.onSurface,
                            ),
                          ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── 3. Category Section ───

  Widget _buildCategorySection() {
    final box = Hive.box<Category>('categories');
    final categories = box.values
        .where((c) =>
            _selectedType == 'transfer' ||
            c.tipeDefault == _selectedType)
        .toList();

    if (_selectedType == 'transfer') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kategori',
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            children: [
              ...categories.map((cat) => _buildCategoryItem(cat)),
              // "Lainnya" with dashed border + add icon
              _buildLainnyaItem(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(Category cat) {
    final isActive = _selectedCategory?.id == cat.id;
    final iconPath = _getCategoryIconPath(cat.ikon);
    final activeBg = AppTokens.statusCritical.withAlpha(25);
    const activeBorder = AppTokens.statusCritical;

    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = cat),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circle with icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isActive ? activeBg : AppTokens.surfaceContainerHigh,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? activeBorder : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 28,
                  height: 28,
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Label in label-mono 10px
            Text(
              cat.namaKategori,
              style: AppTypography.labelMono.copyWith(
                fontSize: 10,
                color: isActive ? AppTokens.onSurface : AppTokens.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLainnyaItem() {
    return GestureDetector(
      onTap: () {
        // Navigate to category management or show dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kelola kategori dari Pengaturan',
              style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 14),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTokens.outlineVariant,
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.add_rounded,
                  size: 24,
                  color: AppTokens.outline,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Lainnya',
              style: AppTypography.labelMono.copyWith(
                fontSize: 10,
                color: AppTokens.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── 4. Transaction Details ───

  Widget _buildTransactionDetails() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Transaksi',
            style: TextStyle(fontFamily: 'Sora',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTokens.onSurface,
            ),
          ),
          const SizedBox(height: 12),

          // Rekening + Buku dropdown (side by side)
          Row(
            children: [
              Expanded(child: _buildRekeningDropdown()),
              const SizedBox(width: 12),
              Expanded(child: _buildBukuDropdown()),
            ],
          ),

          const SizedBox(height: 16),

          // Catatan
          _buildCatatanInput(),

          const SizedBox(height: 16),

          // Tags
          _buildTagsSection(),

          const SizedBox(height: 16),

          // Photo Upload
          _buildPhotoUpload(),
        ],
      ),
    );
  }

  Widget _buildRekeningDropdown() {
    final box = Hive.box<Account>('accounts');
    final accounts = box.values.where((a) => a.isActive).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rekening',
          style: AppTypography.labelMono.copyWith(
            fontSize: 11,
            color: AppTokens.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppTokens.surfaceContainer,
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedAccountId,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 14,
                color: AppTokens.onSurface,
              ),
              hint: Text(
                'Pilih',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 14,
                  color: AppTokens.outlineVariant,
                ),
              ),
              items: accounts.map((acc) {
                return DropdownMenuItem(
                  value: acc.id,
                  child: Text(
                    acc.namaAkun,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedAccountId = v),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBukuDropdown() {
    final box = Hive.box<AccountBook>('account_books');
    final books = box.values.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Buku',
          style: AppTypography.labelMono.copyWith(
            fontSize: 11,
            color: AppTokens.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppTokens.surfaceContainer,
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedBookId,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 14,
                color: AppTokens.onSurface,
              ),
              hint: Text(
                'Pilih',
                style: TextStyle(fontFamily: 'Hanken Grotesk',
                  fontSize: 14,
                  color: AppTokens.outlineVariant,
                ),
              ),
              items: books.map((book) {
                return DropdownMenuItem(
                  value: book.id,
                  child: Text(
                    book.nama,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedBookId = v),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCatatanInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catatan',
          style: AppTypography.labelMono.copyWith(
            fontSize: 11,
            color: AppTokens.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _catatanController,
          style: TextStyle(fontFamily: 'Hanken Grotesk',
            fontSize: 14,
            color: AppTokens.onSurface,
          ),
          decoration: InputDecoration(
            hintText: 'Tambahkan catatan...',
            hintStyle: TextStyle(fontFamily: 'Hanken Grotesk',
              fontSize: 14,
              color: AppTokens.outlineVariant,
            ),
            prefixIcon: const Icon(
              Icons.edit_note_rounded,
              size: 20,
              color: AppTokens.onSurfaceVariant,
            ),
            filled: true,
            fillColor: AppTokens.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              borderSide: const BorderSide(color: AppTokens.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags',
          style: AppTypography.labelMono.copyWith(
            fontSize: 11,
            color: AppTokens.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Existing tags
              ..._tags.map((tag) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(
                        '#$tag',
                        style: AppTypography.labelMono.copyWith(fontSize: 11),
                      ),
                      backgroundColor: AppTokens.primaryFixed,
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () {
                        setState(() => _tags.remove(tag));
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  )),
              // Add tag button
              ActionChip(
                avatar: const Icon(Icons.add_rounded,
                    size: 16, color: AppTokens.primary),
                label: Text(
                  'Tag',
                  style: AppTypography.labelMono.copyWith(
                    fontSize: 11,
                    color: AppTokens.primary,
                  ),
                ),
                backgroundColor: AppTokens.surfaceContainerHigh,
                onPressed: _showAddTagDialog,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  side: const BorderSide(color: AppTokens.outlineVariant),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddTagDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        title: Text(
          'Tambah Tag',
          style: TextStyle(fontFamily: 'Sora',fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Nama tag',
            prefixText: '# ',
          ),
          onSubmitted: (value) {
            final tag = value.trim();
            if (tag.isNotEmpty && !_tags.contains(tag)) {
              setState(() => _tags.add(tag));
            }
            Navigator.of(context).pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final tag = controller.text.trim();
              if (tag.isNotEmpty && !_tags.contains(tag)) {
                setState(() => _tags.add(tag));
              }
              Navigator.of(context).pop();
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUpload() {
    return GestureDetector(
      onTap: () {
        // TODO: Integrate with image_picker
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Fitur foto nota segera hadir',
              style: TextStyle(fontFamily: 'Hanken Grotesk',fontSize: 14),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          border: Border.all(
            color: AppTokens.outlineVariant,
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 32,
              color: AppTokens.outline,
            ),
            const SizedBox(height: 8),
            Text(
              'Foto Nota',
              style: TextStyle(fontFamily: 'Hanken Grotesk',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTokens.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
