// lib/screens/account_list_screen.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/account_model.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import 'add_edit_account_screen.dart';
import 'account_detail_screen.dart';

/// Layar untuk menampilkan daftar akun keuangan pengguna dan mengelola CRUD-nya.
class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  late Box<Account> _accountBox;

  @override
  void initState() {
    super.initState();
    _accountBox = Hive.box<Account>('accounts');
  }

  /// Navigasi ke layar tambah/edit akun.
  void _navigateToAddEditAccount({Account? account}) async {
    final result = await Navigator.of(context).push<Account>(
      MaterialPageRoute(
        builder: (context) => AddEditAccountScreen(account: account),
      ),
    );

    if (result != null) {
      final data = {
        'id': result.id,
        'namaAkun': result.namaAkun,
        'tipeAkun': result.tipeAkun,
        'saldoAwal': result.saldoAwal,
        'saldoSaatIni': result.saldoSaatIni,
        'isActive': result.isActive,
        'accountType': result.accountType,
        'icon': result.icon,
      };
      if (account == null) {
        await _accountBox.put(result.id, result);
        await ApiService.createAccount(data);
      } else {
        await _accountBox.put(result.id, result);
        await ApiService.updateAccount(result.id, data);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Akun ${result.namaAkun} berhasil ${account == null ? 'ditambahkan' : 'diperbarui'}.'),
          backgroundColor: AppTokens.statusSafe,
        ),
      );
    }
  }

  /// Menghapus akun dari Hive dan API.
  void _deleteAccount(Account account) async {
    // Check if account has transactions
    final txBox = Hive.box<Transaction>('transactions');
    final txCount = txBox.values.where((t) =>
        t.fromAccountId == account.id || t.toAccountId == account.id).length;

    if (txCount > 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Akun "${account.namaAkun}" punya $txCount transaksi. '
            'Tidak bisa dihapus. Nonaktifkan saja.',
          ),
          backgroundColor: AppTokens.statusCritical,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun?'),
        content: Text('Akun "${account.namaAkun}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: TextStyle(color: AppTokens.statusCritical)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _accountBox.delete(account.id);
    try { await ApiService.deleteAccount(account.id); } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Akun ${account.namaAkun} berhasil dihapus.'),
        backgroundColor: AppTokens.statusSafe,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddEditAccount(),
            tooltip: 'Tambah Akun Baru',
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<Account>>(
        valueListenable: _accountBox.listenable(),
        builder: (context, box, _) {
          final accounts = box.values.toList()
            ..sort((a, b) => a.namaAkun.compareTo(b.namaAkun));
          
          if (accounts.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada akun yang dibuat.\nTekan tombol + untuk memulai.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppTokens.outline),
              ),
            );
          }

          double totalAsset = 0;
          double totalDebt = 0;
          for (final account in accounts) {
            if (!account.isActive) continue;
            if (account.isAsset) {
              totalAsset += account.saldoSaatIni;
            } else if (account.isDebt) {
              totalDebt += account.saldoSaatIni;
            }
          }
          final netWorth = totalAsset - totalDebt;

          return Column(
            children: [
              _buildNetWorthCard(formatCurrency, netWorth, totalAsset, totalDebt),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: accounts.length,
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                      return Card(
                        margin:
                            const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => AccountDetailScreen(account: account),
                              ),
                            );
                          },
                          onLongPress: () => _navigateToAddEditAccount(account: account),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(
                                  _getAccountIcon(account.accountType),
                                  color: Theme.of(context).primaryColor,
                                  size: 30,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        account.namaAkun,
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Tipe: ${account.tipeAkun}',
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: AppTokens.outline),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Saldo: ${formatCurrency.format(account.saldoSaatIni)}',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: AppTokens.primary),
                                  onPressed: () => _navigateToAddEditAccount(account: account),
                                  tooltip: 'Edit Akun',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppTokens.statusCritical),
                                  onPressed: () => _deleteAccount(account),
                                  tooltip: 'Hapus Akun',
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditAccount(),
        tooltip: 'Tambah Akun Baru',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Helper untuk mendapatkan ikon berdasarkan accountType.
  IconData _getAccountIcon(String accountType) {
    switch (accountType) {
      case 'cash':
        return Icons.money;
      case 'credit_card':
        return Icons.credit_card;
      case 'virtual':
        return Icons.account_balance_wallet;
      case 'deposit':
        return Icons.savings;
      case 'investment':
        return Icons.trending_up;
      case 'loan':
        return Icons.money_off;
      case 'receivable':
        return Icons.receipt_long;
      case 'Bank':
        return Icons.account_balance;
      case 'Cash':
        return Icons.money;
      case 'E-Wallet':
        return Icons.account_balance_wallet;
      case 'Credit Card':
        return Icons.credit_card;
      default:
        return Icons.account_balance_wallet;
    }
  }

  /// Widget kartu Net Worth di atas daftar akun.
  Widget _buildNetWorthCard(
      NumberFormat formatCurrency, double netWorth, double totalAsset, double totalDebt) {
    final isPositive = netWorth >= 0;
    final statusColor = isPositive ? AppTokens.statusSafe : AppTokens.statusCritical;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        boxShadow: [
          BoxShadow(
            color: statusColor.withAlpha(77),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Net Worth',
            style: TextStyle(
              color: AppTokens.onPrimary.withAlpha(180),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${isPositive ? '' : '-'}${formatCurrency.format(netWorth.abs())}',
            style: TextStyle(
              color: AppTokens.onPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Aset',
                      style: TextStyle(color: AppTokens.onPrimary.withAlpha(180), fontSize: 12),
                    ),
                    Text(
                      formatCurrency.format(totalAsset),
                      style: TextStyle(
                        color: AppTokens.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: AppTokens.onPrimary.withAlpha(77),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Utang',
                        style: TextStyle(color: AppTokens.onPrimary.withAlpha(180), fontSize: 12),
                      ),
                      Text(
                        formatCurrency.format(totalDebt),
                        style: TextStyle(
                          color: AppTokens.onPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
