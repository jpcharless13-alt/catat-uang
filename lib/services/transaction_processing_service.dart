// lib/services/transaction_processing_service.dart

import 'dart:convert';
import 'package:catat_uang/main.dart';
import 'package:catat_uang/screens/catat_screen.dart';
import 'package:catat_uang/screens/dashboard_screen.dart';
import 'package:catat_uang/screens/debt_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart'; // Untuk menghasilkan ID unik

// Import model-model yang diperlukan

import '../models/transaction_model.dart';
import '../models/account_model.dart';
import '../models/debt_loan_model.dart';
import '../models/recurring_transaction_model.dart';
import '../models/financial_goal_model.dart';
import '../models/budget_model.dart';
import '../models/safe_balance_model.dart';
import 'saldo_aman_service.dart';

part 'transaction_processing_service_parts/transaction_parser.dart';
part 'transaction_processing_service_parts/transaction_actions.dart';

/// Service untuk memproses transaksi dan parsing AI response
class TransactionProcessingService {
  static String generateUniqueId() {
    return const Uuid().v4(); // Menggunakan UUID untuk ID unik
  }

  /// Handle debt payment preprocessing (fallback atau pre-AI processing)
  /// Fungsi ini akan mencari utang/piutang yang cocok dan membuat transaksi pembayaran.
  /// Dengan AI Gemini yang lebih pintar, fungsi ini mungkin akan jarang terpicu,
  /// namun tetap berguna sebagai lapisan pengaman.
  static Transaction? handleDebtPaymentPreprocessing(
      String text, List<DebtLoan> existingDebtLoans) {
    final textLower = text.toLowerCase();
    if (!textLower.contains('bayar') && !textLower.contains('lunasin')) {
      return null;
    }

    // Coba cari utang/piutang master yang cocok berdasarkan nama pihak
    final relevantDebts = existingDebtLoans
        .where((dl) => textLower.contains(dl.namaPihak.toLowerCase()))
        .toList();

    if (relevantDebts.isEmpty) {
      return null;
    }

    // Ambil yang paling relevan (misal: yang paling baru atau paling spesifik)
    final targetDebt = relevantDebts.first;

    double? parsedNominal;

    // Regex untuk mencari angka
    final numberPattern = RegExp(r'(\d+)');
    final matches = numberPattern.allMatches(textLower);

    // Ambil angka terakhir yang ditemukan, karena seringkali itu nominalnya
    if (matches.isNotEmpty) {
      parsedNominal = double.tryParse(matches.last.group(1)!) ?? 0;
    }

    double nominalToProcess = 0;
    String transactionType = '';
    String description = '';

    if (targetDebt.tipe == 'utang') {
      transactionType = 'pengeluaran';
      description = 'Pembayaran ${targetDebt.namaPihak}';
      if (parsedNominal != null && parsedNominal > 0) {
        nominalToProcess = parsedNominal;
      } else if (targetDebt.cicilanBulanan != null &&
          targetDebt.cicilanBulanan! > 0) {
        nominalToProcess = targetDebt.cicilanBulanan!;
      } else {
        // Jika tidak ada nominal dan tidak ada cicilan bulanan, tidak bisa memproses
        return null;
      }
    } else if (targetDebt.tipe == 'piutang') {
      transactionType = 'pemasukan';
      description = 'Penerimaan dari ${targetDebt.namaPihak}';
      if (parsedNominal != null && parsedNominal > 0) {
        nominalToProcess = parsedNominal;
      } else {
        // Untuk piutang, harus ada nominal yang disebutkan
        return null;
      }
    }

    if (nominalToProcess > 0) {
      return Transaction(
        id: generateUniqueId(),
        type: transactionType,
        kategori: targetDebt
            .namaPihak, // Kategori transaksi pembayaran adalah nama pihak
        nominal: nominalToProcess,
        deskripsi: description,
        timestamp: DateTime.now(),
        debtLoanId: targetDebt.id, // Link ke DebtLoan master
      );
    }
    return null;
  }

  /// Handle text wrapped JSON from AI
  static Future<bool> handleTextWrappedJson(
      String text,
      List<Transaction> batchList,
      String defaultAccountId,
      String defaultIncomeAccountId) async {
    try {
      dynamic decoded = json.decode(text);
      if (decoded is Map &&
          decoded.containsKey('text') &&
          decoded.keys.length == 1) {
        decoded = json.decode(decoded['text']);
      }
      List<dynamic>? actionsList;
      if (decoded is List) {
        actionsList = decoded;
      } else if (decoded is Map) {
        if (decoded['actions'] is List) {
          actionsList = decoded['actions'];
        } else if (decoded['functionCalls'] is List) {
          actionsList = decoded['functionCalls'];
        } else {
          actionsList = [decoded];
        }
      }

      if (actionsList != null) {
        bool handled = false;
        for (var item in actionsList) {
          if (item is Map && item['functionCall'] != null) {
            await _parseAndProcessFunctionCall(
                Map<String, dynamic>.from(item['functionCall']),
                batchList,
                defaultAccountId,
                defaultIncomeAccountId);
            handled = true;
          }
        }
        return handled;
      }
    } on FormatException {
      return false;
    } catch (e) {
      // ignore: avoid_print
      print("Error handling text wrapped JSON: $e");
      return false;
    }
    return false;
  }

  /// Handle single function call from AI
  static Future<bool> handleSingleFunctionCall(
      Map<String, dynamic> functionCall,
      List<Transaction> batchList,
      String defaultAccountId,
      String defaultIncomeAccountId) async {
    await _parseAndProcessFunctionCall(
        functionCall, batchList, defaultAccountId, defaultIncomeAccountId);
    return true;
  }

  /// Parse and process function call from AI
  static Future<void> _parseAndProcessFunctionCall(
      Map<String, dynamic> functionCall,
      List<Transaction> batchList,
      String defaultAccountId,
      String defaultIncomeAccountId) async {
    final name = functionCall['name'];
    final dynamic rawArgs = functionCall['args'];

    if (name == null || rawArgs == null || rawArgs is! Map) {
      return;
    }

    final Map<String, dynamic> args = Map.from(rawArgs);

    // Whitelist fungsi yang diizinkan dari AI untuk mencegah side-effect
    const Set<String> allowedFunctions = {
      'catatTransaksi',
      'transferAntarAkun',
      'catatUtangPiutang'
    };
    if (!allowedFunctions.contains(name)) {
      // ignore: avoid_print
      print("[Parser] Function '$name' ditolak (non-whitelist).");
      return;
    }

    final accountsBox = Hive.box<Account>('accounts');
    final debtLoansBox = Hive.box<DebtLoan>('debt_loans');
    final recurringTransactionsBox =
        Hive.box<RecurringTransaction>('recurring_transactions');
    final goalsBox = Hive.box<FinancialGoal>('goals');
    final budgetsBox = Hive.box<Budget>('budgets');

    // Helper untuk mendapatkan ID akun dari nama akun
    String? getAccountIdFromName(String? accountName) {
      if (accountName == null || accountName.isEmpty) {
        return null;
      }
      try {
        final account = accountsBox.values.firstWhere(
          (a) => a.namaAkun.toLowerCase() == accountName.toLowerCase(),
        );
        return account.id;
      } catch (_) {
        return null;
      }
    }

    switch (name) {
      case 'catatTransaksi':
        // Baca account id mentah dari args (bisa berupa ID atau NAMA akun)
        String? fromAccIdRaw = args['fromAccountId'] as String?;
        String? toAccIdRaw = args['toAccountId'] as String?;

        // Normalisasi timestamp (args['timestamp'] bisa tidak ada/nullable)
        final tsRaw = args['timestamp'];
        DateTime timestamp = (tsRaw is String && tsRaw.isNotEmpty)
            ? (DateTime.tryParse(tsRaw) ?? DateTime.now())
            : DateTime.now();

        // Map nama akun -> ID jika perlu, atau pertahankan ID jika sudah benar
        String? fromAccId = (fromAccIdRaw != null && fromAccIdRaw.isNotEmpty)
            ? (accountsBox.get(fromAccIdRaw) != null
                ? fromAccIdRaw
                : getAccountIdFromName(fromAccIdRaw))
            : null;

        String? toAccId = (toAccIdRaw != null && toAccIdRaw.isNotEmpty)
            ? (accountsBox.get(toAccIdRaw) != null
                ? toAccIdRaw
                : getAccountIdFromName(toAccIdRaw))
            : null;

        // Jika akun tidak disebutkan oleh AI, gunakan default sesuai tipe transaksi
        final txTypeRaw = (args['type'] as String?)?.toLowerCase().trim();
        final txType = (txTypeRaw == 'pemasukan' || txTypeRaw == 'pengeluaran')
            ? txTypeRaw!
            : '';

        // Heuristik koreksi tipe berdasarkan kata kunci pada deskripsi
        final String deskripsi = ((args['deskripsi'] as String?) ?? '').trim();
        final String descLower = deskripsi.toLowerCase();
        const List<String> incomeKeywords = [
          'gaji',
          'bonus',
          'terima',
          'dapat',
          'dikasih',
          'hadiah',
          'refund',
          'tip'
        ];
        const List<String> expenseKeywords = [
          'beli',
          'bayar',
          'biaya',
          'top up',
          'isi saldo',
          'isi pulsa',
          'makan',
          'minum',
          'pinjam',
          'pinjem'
        ];
        bool containsAny(String text, List<String> keys) =>
            keys.any((k) => text.contains(k));
        String decidedType = txType;
        if (decidedType.isEmpty) {
          if (containsAny(descLower, incomeKeywords)) {
            decidedType = 'pemasukan';
          } else if (containsAny(descLower, expenseKeywords)) {
            decidedType = 'pengeluaran';
          }
        } else {
          // Override jika jelas bertentangan
          if (decidedType == 'pengeluaran' &&
              containsAny(descLower, incomeKeywords)) {
            decidedType = 'pemasukan';
          } else if (decidedType == 'pemasukan' &&
              containsAny(descLower, expenseKeywords)) {
            decidedType = 'pengeluaran';
          }
        }

        // Default akun disesuaikan setelah tipe final diputuskan
        if (fromAccId == null && decidedType == 'pengeluaran') {
          if (defaultAccountId.isNotEmpty) {
            fromAccId = defaultAccountId;
          }
          // Fallback: pilih akun aktif pertama jika default tidak tersedia
          if (fromAccId == null) {
            final firstActiveAcc = accountsBox.values.firstWhere(
              (a) => a.isActive,
              orElse: () => Account.empty(),
            );
            if (firstActiveAcc.id.isNotEmpty) {
              fromAccId = firstActiveAcc.id;
            }
          }
        }
        if (toAccId == null && decidedType == 'pemasukan') {
          if (defaultIncomeAccountId.isNotEmpty) {
            toAccId = defaultIncomeAccountId;
          }
          // Fallback: gunakan defaultAccountId atau akun aktif pertama
          if (toAccId == null) {
            if (defaultAccountId.isNotEmpty) {
              toAccId = defaultAccountId;
            } else {
              final firstActiveAcc = accountsBox.values.firstWhere(
                (a) => a.isActive,
                orElse: () => Account.empty(),
              );
              if (firstActiveAcc.id.isNotEmpty) {
                toAccId = firstActiveAcc.id;
              }
            }
          }
        }

        final double nominal = (args['nominal'] as num?)?.toDouble() ?? 0.0;
        double selectedNominal =
            nominal; // Bisa disesuaikan oleh aturan cicilan
        String kategori = ((args['kategori'] as String?) ?? '').trim();
        if (kategori.isEmpty) {
          kategori = 'Lainnya';
        }

        // Heuristik lanjutan untuk utang/piutang dan cicilan berdasarkan deskripsi
        final settingsBox = Hive.box('settings');
        Map<String, dynamic> loanNameMap = Map<String, dynamic>.from(
            settingsBox.get('loanNameToDebtId', defaultValue: {}));

        String? effectiveDebtLoanId = args['debtLoanId'] as String?;
        final cicilanNameMatch =
            RegExp(r'\bcicilan\s+([a-z0-9 ]+)\b').firstMatch(descLower);
        if (effectiveDebtLoanId == null && cicilanNameMatch != null) {
          final alias = cicilanNameMatch.group(1)!.trim().toLowerCase();
          if (loanNameMap.containsKey(alias)) {
            effectiveDebtLoanId = loanNameMap[alias] as String;
          }
        }

        // Disambiguasi frasa “<nama> pinjam ...” (piutang) vs “pinjam ke <nama> ...” (utang)
        final pinjamPihakMatch = RegExp(
                r'^\s*([a-z0-9 ]+)\s(minjem|pinjem|pinjam|meminjam|menjem)\b')
            .firstMatch(descLower);
        final pinjamKeMatch = RegExp(
                r'\b(minjem|pinjem|pinjam|meminjam|menjem)\s+(uang\s+)?ke\s+([a-z0-9 ]+)\b')
            .firstMatch(descLower);
        final pinjamDariMatch = RegExp(
                r'\b(minjem|pinjem|pinjam|meminjam|menjem)\s+(uang\s+)?(dari|dr)\s+([a-z0-9 ]+)\b')
            .firstMatch(descLower);

        // Jika deskripsi seperti "agus pinjam 20rb" → ini PIUTANG (kita meminjamkan ke Agus): catat piutang + pengeluaran
        if (pinjamPihakMatch != null) {
          final subject = pinjamPihakMatch.group(1)!.trim();
          if (subject.isNotEmpty &&
              subject != 'saya' &&
              subject != 'aku' &&
              subject != 'gue') {
            // Link ke piutang jika sudah ada (jangan buat entitas baru di jalur catatTransaksi)
            String namaPihak = subject;
            DebtLoan? existingPiutang = debtLoansBox.values.firstWhere(
              (dl) =>
                  dl.namaPihak.toLowerCase() == namaPihak.toLowerCase() &&
                  dl.tipe == 'piutang',
              orElse: () => DebtLoan.empty(),
            );
            if (existingPiutang.id.isNotEmpty) {
              effectiveDebtLoanId = effectiveDebtLoanId ?? existingPiutang.id;
            }
            // Piutang → transaksi harus pengeluaran (uang keluar)
            decidedType = 'pengeluaran';
            if (fromAccId == null && defaultAccountId.isNotEmpty) {
              fromAccId = defaultAccountId;
            }
          }
        }

        // Jika deskripsi mengandung "pinjam/minjem ... ke <nama>" → ini UTANG (kita meminjam dari <nama>): catat utang + pemasukan
        if (pinjamKeMatch != null) {
          final pihak = pinjamKeMatch.group(3)!.trim();
          if (pihak.isNotEmpty) {
            DebtLoan? existingUtang = debtLoansBox.values.firstWhere(
              (dl) =>
                  dl.namaPihak.toLowerCase() == pihak.toLowerCase() &&
                  dl.tipe == 'utang',
              orElse: () => DebtLoan.empty(),
            );
            if (existingUtang.id.isNotEmpty) {
              effectiveDebtLoanId = effectiveDebtLoanId ?? existingUtang.id;
            }
            // Utang → transaksi harus pemasukan (uang masuk)
            decidedType = 'pemasukan';
            if (toAccId == null && defaultIncomeAccountId.isNotEmpty) {
              toAccId = defaultIncomeAccountId;
            }
          }
        }

        // Jika deskripsi mengandung 'pinjam dari/dr <nama>' → ini UTANG (kita meminjam dari <nama>): catat utang + pemasukan
        if (pinjamDariMatch != null) {
          final pihak = pinjamDariMatch.group(4)!.trim();
          if (pihak.isNotEmpty) {
            DebtLoan? existingUtang2 = debtLoansBox.values.firstWhere(
              (dl) =>
                  dl.namaPihak.toLowerCase() == pihak.toLowerCase() &&
                  dl.tipe == 'utang',
              orElse: () => DebtLoan.empty(),
            );
            if (existingUtang2.id.isNotEmpty) {
              effectiveDebtLoanId = effectiveDebtLoanId ?? existingUtang2.id;
            }
            // Utang → pemasukan (uang masuk)
            decidedType = 'pemasukan';
            if (toAccId == null && defaultIncomeAccountId.isNotEmpty) {
              toAccId = defaultIncomeAccountId;
            }
          }
        }

        // Heuristik Repayment Piutang: '<nama> bayar|balikin|ngembaliin ...' → pemasukan linked ke piutang
        final repayMatch =
            RegExp(r'^\s*([a-z0-9 ]+)\s+(bayar|balikin|ngembaliin|gantiin)\b')
                .firstMatch(descLower);
        if (repayMatch != null) {
          final pihak = repayMatch.group(1)!.trim();
          if (pihak.isNotEmpty) {
            // Cari DebtLoan tipe piutang berdasarkan nama pihak atau alias
            DebtLoan existingPiutang = debtLoansBox.values.firstWhere(
              (dl) =>
                  dl.tipe == 'piutang' &&
                  dl.namaPihak.toLowerCase() == pihak.toLowerCase(),
              orElse: () => DebtLoan.empty(),
            );
            if (existingPiutang.id.isEmpty) {
              // Coba alias mapping dari settings
              for (final entry in loanNameMap.entries) {
                final alias = entry.key.toString().toLowerCase();
                if (pihak.toLowerCase().contains(alias)) {
                  final dl = debtLoansBox.get(entry.value);
                  if (dl is DebtLoan && dl.tipe == 'piutang') {
                    existingPiutang = dl;
                    break;
                  }
                }
              }
            }
            if (existingPiutang.id.isNotEmpty) {
              effectiveDebtLoanId = effectiveDebtLoanId ?? existingPiutang.id;
              decidedType = 'pemasukan';
              if (toAccId == null && defaultIncomeAccountId.isNotEmpty) {
                toAccId = defaultIncomeAccountId;
              }
            }
          }
        }

        // Aturan Pembayaran Cicilan (UTANG/PIUTANG) berbasis nama pihak dan kata kunci
        // - Aktif jika ada kata 'bayar' atau 'cicilan' atau 'angsuran' pada deskripsi.
        // - Dukungan alias: mapping loanNameToDebtId atau nama pihak dengan normalisasi.
        // - Jika nominal tidak disebut dan cicilanBulanan ada → gunakan cicilanBulanan.
        // - Jika nominal disebut dan == cicilanBulanan → dianggap pembayaran cicilan (linked).
        // - Jika nominal disebut dan != cicilanBulanan → transaksi biasa TANPA link.
        //   UTANG → pengeluaran (fromAccountId), PIUTANG → pemasukan (toAccountId).
        {
          bool hasPayKeywords = descLower.contains('bayar') ||
              descLower.contains('cicilan') ||
              descLower.contains('angsuran');
          bool paymentResolved = false;

          String norm(String s) =>
              s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

          DebtLoan findDebtByDesc(String tipe) {
            // 1) coba alias dari settings
            for (final entry in loanNameMap.entries) {
              final alias = entry.key.toString().toLowerCase();
              if (alias.isNotEmpty && descLower.contains(alias)) {
                final dlCandidate = debtLoansBox.get(entry.value);
                if (dlCandidate != null && dlCandidate.tipe == tipe) {
                  return dlCandidate;
                }
              }
            }
            // 2) fallback: normalisasi string dan substring match nama pihak
            final descN = norm(descLower);
            try {
              return debtLoansBox.values.firstWhere(
                (dl) =>
                    dl.tipe == tipe &&
                    dl.namaPihak.isNotEmpty &&
                    descN.contains(norm(dl.namaPihak)),
              );
            } catch (_) {
              return DebtLoan.empty();
            }
          }

          // Cari utang/piutang yang namanya muncul di deskripsi
          DebtLoan matchedUtang = findDebtByDesc('utang');
          if (matchedUtang.id.isNotEmpty &&
              hasPayKeywords &&
              !paymentResolved) {
            final double cicil = matchedUtang.cicilanBulanan ?? 0.0;
            if (selectedNominal <= 0 && cicil > 0) {
              selectedNominal = cicil;
            }
            if (selectedNominal > 0) {
              if (cicil > 0 && (selectedNominal - cicil).abs() > 0.0001) {
                // nominal berbeda → transaksi biasa tanpa link
              } else {
                decidedType = 'pengeluaran';
                effectiveDebtLoanId = matchedUtang.id;
                if (fromAccId == null && defaultAccountId.isNotEmpty) {
                  fromAccId = defaultAccountId;
                }
                paymentResolved = true;
              }
            }
          }

          DebtLoan matchedPiutang = findDebtByDesc('piutang');
          if (matchedPiutang.id.isNotEmpty &&
              hasPayKeywords &&
              !paymentResolved) {
            final double cicil = matchedPiutang.cicilanBulanan ?? 0.0;
            if (selectedNominal <= 0 && cicil > 0) {
              selectedNominal = cicil;
            }
            if (selectedNominal > 0) {
              if (cicil > 0 && (selectedNominal - cicil).abs() > 0.0001) {
                // nominal berbeda → transaksi biasa tanpa link
              } else {
                decidedType = 'pemasukan';
                effectiveDebtLoanId = matchedPiutang.id;
                if (toAccId == null && defaultIncomeAccountId.isNotEmpty) {
                  toAccId = defaultIncomeAccountId;
                }
                paymentResolved = true;
              }
            }
          }
        }

        // Normalize accounts for non-transfer transactions after final type is decided
        if (decidedType == 'pemasukan') {
          // Income should credit destination account only
          fromAccId = null;
          if (toAccId == null) {
            if (defaultIncomeAccountId.isNotEmpty) {
              toAccId = defaultIncomeAccountId;
            } else if (defaultAccountId.isNotEmpty) {
              toAccId = defaultAccountId;
            } else {
              final firstActiveAcc = accountsBox.values.firstWhere(
                (a) => a.isActive,
                orElse: () => Account.empty(),
              );
              if (firstActiveAcc.id.isNotEmpty) {
                toAccId = firstActiveAcc.id;
              }
            }
          }
        } else if (decidedType == 'pengeluaran') {
          // Expense should debit source account only
          toAccId = null;
          if (fromAccId == null) {
            if (defaultAccountId.isNotEmpty) {
              fromAccId = defaultAccountId;
            } else {
              final firstActiveAcc = accountsBox.values.firstWhere(
                (a) => a.isActive,
                orElse: () => Account.empty(),
              );
              if (firstActiveAcc.id.isNotEmpty) {
                fromAccId = firstActiveAcc.id;
              }
            }
          }
        }

        if (decidedType.isEmpty || selectedNominal <= 0 || deskripsi.isEmpty) {
          // ignore: avoid_print
          print(
              "[Parser] catatTransaksi ditolak: type='$txTypeRaw'→'$decidedType', nominal=$selectedNominal, deskripsi='$deskripsi'");
          return;
        }

        final newTransaction = Transaction(
          id: generateUniqueId(),
          type: decidedType,
          kategori: kategori,
          nominal: selectedNominal,
          deskripsi: deskripsi,
          timestamp: timestamp,
          debtLoanId: effectiveDebtLoanId,
          fromAccountId: fromAccId,
          toAccountId: toAccId,
          linkedGoalId: args['linkedGoalId'] as String?,
          tags: (args['tags'] as List?)?.cast<String>(),
        );

        // ================== LOGGING UNTUK DEBUG ==================
        // ignore: avoid_print
        print("--- [Parser] Objek Transaksi Dibuat ---");
        // ignore: avoid_print
        print("Deskripsi: ${newTransaction.deskripsi}");
        // ignore: avoid_print
        print("Kategori: ${newTransaction.kategori}");
        // ignore: avoid_print
        print("Nominal: ${newTransaction.nominal}");
        // ========================================================

        batchList.add(newTransaction);

        // Side-effects (balances, goals, debt status) will be handled when persisting in UI layer.
        break;

      case 'transferAntarAkun':
        final String? dariAkunRaw = args['dariAkun'] as String?;
        final String? keAkunRaw = args['keAkun'] as String?;
        final double nominal = (args['nominal'] as num?)?.toDouble() ?? 0.0;

        if (dariAkunRaw == null || keAkunRaw == null || nominal <= 0) {
          break; // Data tidak lengkap, batalkan.
        }

        // Dapatkan ID akun dari nama atau gunakan ID jika sudah disediakan
        final fromAccountId = accountsBox.get(dariAkunRaw) != null
            ? dariAkunRaw
            : getAccountIdFromName(dariAkunRaw);
        final toAccountId = accountsBox.get(keAkunRaw) != null
            ? keAkunRaw
            : getAccountIdFromName(keAkunRaw);

        // Jika salah satu akun tidak ditemukan, batalkan.
        if (fromAccountId == null || toAccountId == null) {
          // TODO: Beri feedback ke pengguna bahwa akun tidak ditemukan.
          break;
        }

        // Validasi saldo cukup pada akun sumber
        final fromAcc = accountsBox.get(fromAccountId);
        if (fromAcc == null || fromAcc.saldoSaatIni < nominal) {
          // ignore: avoid_print
          print(
              "[Parser] Transfer ditolak: saldo akun sumber tidak mencukupi (saldo=${fromAcc?.saldoSaatIni}, nominal=$nominal).");
          break;
        }

        // Simpan sebagai SATU transaksi bertipe 'transfer' agar tidak memengaruhi total pemasukan/pengeluaran
        final transferTransaction = Transaction(
          id: generateUniqueId(),
          type: 'transfer',
          kategori: 'Transfer',
          nominal: nominal,
          deskripsi: 'Transfer dari $dariAkunRaw ke $keAkunRaw',
          timestamp: DateTime.now(),
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
        );

        batchList.add(transferTransaction);
        break;

      case 'catatUtangPiutang':

        // AI akan menghasilkan namaPihak, tipe, jumlahPokok, dll.
        final debtLoanId = generateUniqueId();
        DateTime tanggalMulai =
            DateTime.tryParse(args['tanggalMulai'] as String) ?? DateTime.now();
        DateTime? tanggalJatuhTempo = args['tanggalJatuhTempo'] != null
            ? DateTime.tryParse(args['tanggalJatuhTempo'] as String)
            : null;

        final newDebtLoan = DebtLoan(
          id: debtLoanId,
          userId: 'default_user', // TODO: Ganti dengan userId aktual
          namaPihak: args['namaPihak'] as String,
          tipe: args['tipe'] as String,
          jumlahPokok: (args['jumlahPokok'] as num).toDouble(),
          jumlahTerbayar: 0.0, // Baru dibuat, jadi 0
          tanggalMulai: tanggalMulai,
          tanggalJatuhTempo: tanggalJatuhTempo,
          deskripsi: args['deskripsi'] as String? ?? '',
          cicilanBulanan: (args['cicilanBulanan'] as num?)?.toDouble(),
          tenorBulan: (args['tenorBulan'] as num?)?.toInt(),
        );
        await debtLoansBox.put(newDebtLoan.id, newDebtLoan);

        // Buat transaksi terkait (pemasukan untuk utang, pengeluaran untuk piutang)
        final relatedTransactionType =
            (newDebtLoan.tipe == 'utang') ? 'pemasukan' : 'pengeluaran';
        final relatedTransactionAccountId = (newDebtLoan.tipe == 'utang')
            ? defaultIncomeAccountId
            : defaultAccountId;

        final relatedTransaction = Transaction(
          id: generateUniqueId(),
          type: relatedTransactionType,
          kategori: newDebtLoan.namaPihak, // Kategori adalah nama pihak
          nominal: newDebtLoan.jumlahPokok,
          deskripsi: (newDebtLoan.tipe == 'utang')
              ? 'Menerima pinjaman dari ${newDebtLoan.namaPihak}'
              : 'Memberi pinjaman kepada ${newDebtLoan.namaPihak}',
          timestamp: DateTime.now()
              .add(const Duration(milliseconds: 1)), // Sedikit beda waktu
          debtLoanId: newDebtLoan.id,
          fromAccountId: (newDebtLoan.tipe == 'piutang')
              ? relatedTransactionAccountId
              : null,
          toAccountId: (newDebtLoan.tipe == 'utang')
              ? relatedTransactionAccountId
              : null,
        );

        // Cegah duplikasi: jika batchList sudah punya transaksi pokok yang sama, jangan tambah lagi
        final lowerPihak = newDebtLoan.namaPihak.toLowerCase();
        final bool duplicateExists = batchList.any((t) {
          final desc = t.deskripsi.toLowerCase();
          final kat = t.kategori.toLowerCase();
          final sameType = t.type == relatedTransactionType;
          final sameNominal =
              (t.nominal - newDebtLoan.jumlahPokok).abs() < 0.0001;
          final mentionPihak = desc.contains(lowerPihak) || kat == lowerPihak;
          final sameDebt =
              (t.debtLoanId != null && t.debtLoanId == newDebtLoan.id);
          return sameType && sameNominal && (mentionPihak || sameDebt);
        });
        if (!duplicateExists) {
          batchList.add(relatedTransaction);
        } else {
          // ignore: avoid_print
          print(
              "[Parser] Skip relatedTransaction: duplikat pokok pinjaman terdeteksi.");
        }
        // Side-effects will be handled when persisting in UI layer.
        break;

      case 'createRecurringTransaction':
        DateTime tanggalMulaiRec =
            DateTime.tryParse(args['tanggalMulai'] as String) ?? DateTime.now();
        DateTime? tanggalAkhirRec = args['tanggalAkhir'] != null
            ? DateTime.tryParse(args['tanggalAkhir'] as String)
            : null;

        final newRecurringTransaction = RecurringTransaction(
          id: generateUniqueId(),
          userId: 'default_user', // TODO: Ganti dengan userId aktual
          type: args['type'] as String,
          kategori: args['kategori'] as String,
          nominal: (args['nominal'] as num).toDouble(),
          deskripsi: args['deskripsi'] as String,
          frekuensi: args['frekuensi'] as String,
          tanggalMulai: tanggalMulaiRec,
          tanggalAkhir: tanggalAkhirRec,
          fromAccountId: args['fromAccountId'] as String?,
          toAccountId: args['toAccountId'] as String?,
          linkedGoalId: args['linkedGoalId'] as String?,
          debtLoanId: args['debtLoanId'] as String?,
          nextDueDate: calculateNextDueDate(
              tanggalMulaiRec, args['frekuensi'] as String),
        );
        await recurringTransactionsBox.put(
            newRecurringTransaction.id, newRecurringTransaction);
        break;

      case 'createFinancialGoal':
        DateTime targetTanggalGoal =
            DateTime.tryParse(args['targetTanggal'] as String) ??
                DateTime.now();
        final newGoal = FinancialGoal(
          id: generateUniqueId(),
          namaTujuan: args['namaTujuan'] as String,
          targetNominal: (args['targetNominal'] as num).toDouble(),
          danaTerkumpul: 0.0, // Baru dibuat, jadi 0
          targetTanggal: targetTanggalGoal,
          deskripsiTujuan: args['deskripsiTujuan'] as String?,
          prioritas: (args['prioritas'] as num?)?.toInt(),
        );
        await goalsBox.put(newGoal.id, newGoal);
        break;

      case 'updateFinancialGoal':
        final goalId = args['goalId'] as String;
        final amount = (args['amount'] as num).toDouble();
        final existingGoal = goalsBox.get(goalId);
        if (existingGoal != null) {
          final updatedGoal = existingGoal.copyWith(
            danaTerkumpul: existingGoal.danaTerkumpul + amount,
          );
          await goalsBox.put(goalId, updatedGoal);
        }
        break;

      case 'createBudget':
        DateTime tanggalMulaiBudget =
            DateTime.tryParse(args['tanggalMulai'] as String) ?? DateTime.now();
        final newBudget = Budget(
          id: generateUniqueId(),
          userId: 'default_user', // TODO: Ganti dengan userId aktual
          kategori: args['kategori'] as String,
          totalAnggaran: (args['totalAnggaran'] as num).toDouble(),
          periode: args['periode'] as String,
          tanggalMulai: tanggalMulaiBudget,
        );
        await budgetsBox.put(newBudget.id, newBudget);
        break;

      case 'updateBudget':
        final budgetId = args['budgetId'] as String;
        final existingBudget = budgetsBox.get(budgetId);
        if (existingBudget != null) {
          double? newTotalAnggaran =
              (args['totalAnggaran'] as num?)?.toDouble();
          String? newPeriode = args['periode'] as String?;
          DateTime? newTanggalMulai = args['tanggalMulai'] != null
              ? DateTime.tryParse(args['tanggalMulai'] as String)
              : null;

          final updatedBudget = existingBudget.copyWith(
            totalAnggaran: newTotalAnggaran,
            periode: newPeriode,
            tanggalMulai: newTanggalMulai,
          );
          await budgetsBox.put(budgetId, updatedBudget);
        }
        break;

      case 'navigateTo':
        await TransactionActions.handleNavigation(args);
        break;

      default:
        // ignore: avoid_print
        print("Unknown function call: $name");
        break;
    }
  }

  /// Memperbarui saldo akun setelah transaksi dicatat.
  static Future<void> updateAccountBalances(Transaction transaction) async {
    final accountsBox = Hive.box<Account>('accounts');

    if (transaction.fromAccountId != null) {
      final fromAccount = accountsBox.get(transaction.fromAccountId);
      if (fromAccount != null) {
        final updatedAccount = fromAccount.copyWith(
          saldoSaatIni: fromAccount.saldoSaatIni - transaction.nominal,
        );
        await accountsBox.put(fromAccount.id, updatedAccount);
      }
    }

    if (transaction.toAccountId != null) {
      final toAccount = accountsBox.get(transaction.toAccountId);
      if (toAccount != null) {
        final updatedAccount = toAccount.copyWith(
          saldoSaatIni: toAccount.saldoSaatIni + transaction.nominal,
        );
        await accountsBox.put(toAccount.id, updatedAccount);
      }
    }
  }

  /// Memperbarui progres tujuan finansial setelah transaksi dicatat.
  static Future<void> updateFinancialGoalProgress(
      Transaction transaction) async {
    if (transaction.linkedGoalId == null || transaction.type != 'pemasukan') {
      return;
    }

    final goalsBox = Hive.box<FinancialGoal>('goals');
    final goal = goalsBox.get(transaction.linkedGoalId);

    if (goal != null) {
      final updatedGoal = goal.copyWith(
        danaTerkumpul: goal.danaTerkumpul + transaction.nominal,
      );
      await goalsBox.put(goal.id, updatedGoal);
    }
  }

  /// Memperbarui status pembayaran utang/piutang setelah transaksi dicatat.
  static Future<void> updateDebtLoanPaymentStatus(
      Transaction transaction) async {
    if (transaction.debtLoanId == null) {
      return;
    }

    final debtLoansBox = Hive.box<DebtLoan>('debt_loans');
    final debtLoan = debtLoansBox.get(transaction.debtLoanId);

    if (debtLoan != null) {
      double newJumlahTerbayar = debtLoan.jumlahTerbayar;
      if (transaction.type == 'pengeluaran' && debtLoan.tipe == 'utang') {
        newJumlahTerbayar += transaction.nominal;
      } else if (transaction.type == 'pemasukan' &&
          debtLoan.tipe == 'piutang') {
        newJumlahTerbayar += transaction.nominal;
      }

      final updatedDebtLoan = debtLoan.copyWith(
        jumlahTerbayar: newJumlahTerbayar,
      );
      await debtLoansBox.put(debtLoan.id, updatedDebtLoan);
    }
  }

  /// Menghitung tanggal jatuh tempo berikutnya untuk transaksi berulang.
  static DateTime calculateNextDueDate(DateTime startDate, String frequency) {
    DateTime nextDate = startDate;
    switch (frequency.toLowerCase()) {
      case 'harian':
        nextDate = nextDate.add(const Duration(days: 1));
        break;
      case 'mingguan':
        nextDate = nextDate.add(const Duration(days: 7));
        break;
      case 'bulanan':
        nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);
        break;
      case 'tahunan':
        nextDate = DateTime(nextDate.year + 1, nextDate.month, nextDate.day);
        break;
    }
    return nextDate;
  }

  /// Cek saldo aman setelah transaksi tercatat.
  /// Jika saldo akun yang terlibat < batas harian, kirim notifikasi peringatan.
  static Future<void> checkSafeBalanceAfterTransaction(
      Transaction transaction) async {
    try {
      final saldoAmanBox = Hive.box<SaldoAmanConfig>('saldo_aman');
      if (saldoAmanBox.isEmpty) return;

      final config = saldoAmanBox.values.first;
      if (!config.isActive) return;

      final accountsBox = Hive.box<Account>('accounts');
      final totalSaldo = accountsBox.values
          .where((a) => a.isActive)
          .fold(0.0, (sum, a) => sum + a.saldoSaatIni);

      final totalTagihan =
          SaldoAmanService.hitungTotalTagihan(config.tagihanWajib);
      final uangFleksibel = SaldoAmanService.hitungUangFleksibel(
          totalSaldo, totalTagihan, config.targetTabungan);
      final hariTersisa =
          SaldoAmanService.hitungHariTersisa(config.tanggalMasukUang);
      final batasHarian =
          SaldoAmanService.hitungBatasHarian(uangFleksibel, hariTersisa);

      // Jika mode darurat, kirim notifikasi
      if (SaldoAmanService.isModeDarurat(batasHarian, hariTersisa)) {
        // Notifikasi akan ditangani oleh SmartNotificationService
        // Cukup simpan flag agar UI bisa menampilkan peringatan
        final settingsBox = Hive.box('settings');
        settingsBox.put('saldo_aman_darurat', true);
      } else {
        final settingsBox = Hive.box('settings');
        settingsBox.put('saldo_aman_darurat', false);
      }
    } catch (_) {
      // Silent fail — tidak boleh ganggu flow utama transaksi
    }
  }

}
