// lib/services/transaction_processing_service_debug.dart

import 'dart:convert';
import 'dart:math';
import '../models/transaction_model.dart';
import '../models/debt_loan_model.dart'; // Import DebtLoan model

class TransactionProcessingService {
  static String generateUniqueId() {
    return '${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(99999)}';
  }

  // PERBAIKAN TOTAL: Fungsi ini diubah untuk bekerja dengan model DebtLoan yang baru
  static Transaction? handleDebtPaymentPreprocessing(
      String text, List<DebtLoan> existingDebtLoans) {
    final textLower = text.toLowerCase();
    if (!textLower.contains('bayar')) return null;

    final relevantDebts = existingDebtLoans
        .where((dl) => textLower.contains(dl.namaPihak.toLowerCase()))
        .toList();

    if (relevantDebts.isEmpty) return null;

    final targetDebt = relevantDebts.first;

    double? parsedNominal;
    final numberPattern = RegExp(r'(\d+)');
    final matches = numberPattern.allMatches(textLower);

    if (matches.isNotEmpty) {
      parsedNominal = double.tryParse(matches.last.group(1)!) ?? 0;
    }

    double nominalToPay = 0;
    String paymentType = '';
    String description = '';

    if (targetDebt.tipe == 'utang') {
      paymentType = 'pengeluaran';
      description = 'Pembayaran ${targetDebt.namaPihak}';
      if (parsedNominal != null && parsedNominal > 0) {
        nominalToPay = parsedNominal;
      } else if (targetDebt.cicilanBulanan != null &&
          targetDebt.cicilanBulanan! > 0) {
        nominalToPay = targetDebt.cicilanBulanan!;
      } else {
        return null;
      }
    } else if (targetDebt.tipe == 'piutang') {
      paymentType = 'pemasukan';
      description = 'Pelunasan dari ${targetDebt.namaPihak}';
      if (parsedNominal != null && parsedNominal > 0) {
        nominalToPay = parsedNominal;
      } else {
        return null;
      }
    }

    if (nominalToPay > 0) {
      return Transaction(
          id: generateUniqueId(),
          type: paymentType,
          kategori: targetDebt.namaPihak,
          nominal: nominalToPay,
          deskripsi: description,
          timestamp: DateTime.now(),
          debtLoanId: targetDebt.id);
    }
    return null;
  }

  // Fallback parser disederhanakan
  static List<Transaction> fallbackParser(String text) {
    final transactions = <Transaction>[];
    final commands = text.split(RegExp(r'\s*\|\s*'));

    for (final command in commands) {
      double nominal = 0.0;
      String description = command;
      String type = 'pengeluaran';

      final nominalPattern = RegExp(r'(\d+)\s*$');
      final nominalMidPattern = RegExp(r'(\d+)');
      Match? match = nominalPattern.firstMatch(command) ??
          nominalMidPattern.firstMatch(command);

      if (match != null) {
        nominal = double.tryParse(match.group(1)!) ?? 0.0;
        description = command.replaceAll(match.group(0)!, '').trim();
      }

      if (command.contains('dapat') ||
          command.contains('terima') ||
          command.contains('gaji')) {
        type = 'pemasukan';
      }

      String kategori = 'Lainnya';
      if (description.isNotEmpty) {
        final words = description.split(' ');
        if (words.isNotEmpty) {
          kategori = _capitalize(words[0]);
        }
      }

      if (nominal > 0) {
        transactions.add(Transaction(
          id: generateUniqueId(),
          type: type,
          kategori: kategori,
          nominal: nominal,
          deskripsi: description,
          timestamp: DateTime.now(),
        ));
      }
    }
    return transactions;
  }

  // Fungsi-fungsi lain di-update untuk menghapus konsep 'isNewLoan' yang sudah tidak ada
  static bool handleSingleFunctionCall(
      Map<String, dynamic> functionCall, List<Transaction> batchList) {
    parseAndAddTransaction(functionCall, batchList);
    return true;
  }

  static bool handleTextWrappedJson(String text, List<Transaction> batchList) {
    try {
      dynamic decoded = json.decode(text);
      List<dynamic>? actionsList;
      if (decoded is List) {
        actionsList = decoded;
      } else if (decoded is Map && decoded['functionCalls'] is List) {
        actionsList = decoded['functionCalls'];
      }

      if (actionsList != null) {
        bool handled = false;
        for (var item in actionsList) {
          if (item is Map && item['functionCall'] is Map) {
            parseAndAddTransaction(
                Map<String, dynamic>.from(item['functionCall']), batchList);
            handled = true;
          }
        }
        return handled;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  static void parseAndAddTransaction(
      Map<String, dynamic> functionCall, List<Transaction> batchList) {
    final name = functionCall['name'];
    final dynamic rawArgs = functionCall['args'];

    if (name == null || rawArgs == null || rawArgs is! Map) return;

    final Map<String, dynamic> args = Map.from(rawArgs);

    if (name == 'catatTransaksi') {
      batchList.add(Transaction.fromJson(args, indexInBatch: batchList.length));
    } else if (name == 'catatUtangPiutang') {
      // Logic untuk utang piutang sekarang ditangani oleh service utama
      // Fallback ini hanya akan membuat transaksi biasa
      batchList.add(Transaction.fromJson({
        'type': args['tipe'] == 'utang' ? 'pemasukan' : 'pengeluaran',
        'kategori': args['namaPihak'],
        'nominal': args['jumlahPokok'],
        'deskripsi': args['deskripsi'] ?? 'Pinjaman baru',
        'timestamp': args['tanggalMulai']
      }, indexInBatch: batchList.length));
    }
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    return "${text[0].toUpperCase()}${text.substring(1).toLowerCase()}";
  }
}
