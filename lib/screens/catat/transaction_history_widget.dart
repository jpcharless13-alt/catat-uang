// Part file for CatatScreen: transaction history UI (filter chips, transaction list)
// ignore_for_file: invalid_use_of_protected_member, library_private_types_in_public_api

part of 'package:catat_uang/screens/catat_screen.dart';

extension TransactionHistoryWidget on _CatatScreenState {
  // WIDGET BARU UNTUK FILTER LANJUTAN
  Widget buildAdvancedFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          // Filter Kategori
          DropdownButtonFormField<String>(
            value: _selectedCategoryFilter,
            decoration: const InputDecoration(
              labelText: 'Filter Kategori',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: ['Semua Kategori', ..._categories.map((c) => c.namaKategori)]
                .map((String value) => DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedCategoryFilter = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          // Filter Tanggal
          DropdownButtonFormField<String>(
            value: _selectedDateFilterPreset,
            decoration: const InputDecoration(
              labelText: 'Filter Periode',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: ['Hari ini', 'Bulan ini', 'Tahun ini', 'Pilih Rentang...']
                .map((String value) => DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    ))
                .toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedDateFilterPreset = newValue;
                  if (newValue == 'Pilih Rentang...') {
                    _showDateRangePicker();
                  }
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget buildFilterChips() {
    final filters = ['Semua', 'Pemasukan', 'Pengeluaran', 'Transfer'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters
            .map((filter) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (selected) {
                      if (mounted) setState(() => _selectedFilter = filter);
                    })))
            .toList(),
      ),
    );
  }

  Widget buildTransactionList(List<Transaction> filteredTransaksi) {
    if (filteredTransaksi.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Tidak ada transaksi untuk filter ini.')),
      );
    }

    // Menggunakan Column untuk menghindari masalah rendering pada nested ListView
    return Column(
      children: filteredTransaksi.map((t) {
        return CatatTransactionCard(
          transaction: t,
          accounts: _accounts,
          debtLoans: _debtLoans,
          onTap: () => navigateToTransactionForm(transaction: t),
          onDelete: () => deleteTransaction(t.id),
        );
      }).toList(),
    );
  }
}

class CatatTransactionCard extends StatelessWidget {
  final Transaction transaction;
  final List<Account> accounts;
  final List<DebtLoan> debtLoans;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const CatatTransactionCard({
    super.key,
    required this.transaction,
    required this.accounts,
    required this.debtLoans,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final formattedDate =
        DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(transaction.timestamp);

    final bool isTransfer = transaction.type == 'transfer' ||
        (transaction.fromAccountId != null && transaction.toAccountId != null);

    Color color;
    IconData icon;

    if (isTransfer) {
      color = Colors.blue;
      icon = Icons.swap_horiz;
    } else {
      switch (transaction.type) {
        case 'pemasukan':
          color = Colors.green;
          icon = Icons.arrow_downward;
          break;
        case 'pengeluaran':
          color = Colors.red;
          icon = Icons.arrow_upward;
          break;
        default:
          color = Colors.grey;
          icon = Icons.question_mark;
      }
    }

    final fromAccount = accounts
        .where((a) => a.id == transaction.fromAccountId)
        .map((a) => a.namaAkun)
        .firstOrNull;
    final toAccount = accounts
        .where((a) => a.id == transaction.toAccountId)
        .map((a) => a.namaAkun)
        .firstOrNull;

    final relatedDebtLoan = transaction.debtLoanId != null
        ? debtLoans.where((dl) => dl.id == transaction.debtLoanId).firstOrNull
        : null;

    Widget titleWidget;
    Widget subtitleWidget;
    bool isThreeLine = false;

    if (isTransfer) {
      titleWidget = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              transaction.kategori.isNotEmpty
                  ? transaction.kategori
                  : 'Transfer',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Chip(
            label: const Text('Transfer', style: TextStyle(fontSize: 10)),
            backgroundColor: Colors.blue.shade100,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        ],
      );
      subtitleWidget =
          Text('${fromAccount ?? '?'} → ${toAccount ?? '?'}\n$formattedDate');
      isThreeLine = true;
    } else if (relatedDebtLoan != null) {
      titleWidget = Text(
        transaction.kategori,
        style: const TextStyle(fontWeight: FontWeight.bold),
      );
      final sisaUtang =
          relatedDebtLoan.jumlahPokok - relatedDebtLoan.jumlahTerbayar;
      final isLunas = sisaUtang <= 0;

      subtitleWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${transaction.deskripsi}\n$formattedDate'),
          const SizedBox(height: 4),
          Text(
            'Total: ${formatCurrency.format(relatedDebtLoan.jumlahPokok)}',
            style: const TextStyle(fontSize: 12),
          ),
          if (!isLunas)
            Text(
              'Sisa: ${formatCurrency.format(sisaUtang)}',
              style: TextStyle(
                color:
                    relatedDebtLoan.tipe == 'utang' ? Colors.red : Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            )
          else
            const Text(
              'LUNAS',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
        ],
      );
      isThreeLine = true;
    } else {
      titleWidget = Text(
        transaction.kategori,
        style: const TextStyle(fontWeight: FontWeight.bold),
      );
      List<String> subtitleParts = [];
      if (transaction.deskripsi.isNotEmpty) {
        subtitleParts.add(transaction.deskripsi);
      }
      if (fromAccount != null) {
        subtitleParts.add('Dari: $fromAccount');
      } else if (toAccount != null) {
        subtitleParts.add('Ke: $toAccount');
      }
      subtitleParts.add(formattedDate);

      subtitleWidget = Text(subtitleParts.join('\n'));
      isThreeLine = subtitleParts.length > 1;
    }

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: color),
          title: titleWidget,
          subtitle: subtitleWidget,
          isThreeLine: isThreeLine,
          trailing: Text(
            formatCurrency.format(transaction.nominal),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
