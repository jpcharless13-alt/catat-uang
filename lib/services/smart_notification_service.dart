// lib/services/smart_notification_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import 'package:catat_uang/models/transaction_model.dart';
import 'package:catat_uang/models/budget_model.dart';
import 'package:catat_uang/models/debt_loan_model.dart';
import 'package:catat_uang/models/financial_goal_model.dart';
import 'package:catat_uang/models/recurring_transaction_model.dart';
import 'package:catat_uang/services/notification_service.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class SmartNotificationService {
  static final _notificationService = NotificationService();
  static final _formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  static int _notifIdCounter = 0;

  static Future<void> checkAllTriggers() async {
    debugPrint("✅ Menjalankan pengecekan notifikasi pintar...");

    final settingsBox = Hive.box('settings');
    final String activePersona = settingsBox.get('notification_persona',
        defaultValue: 'Gaya Hidup Kekinian');

    await Hive.openBox<Transaction>('transactions');
    await Hive.openBox<Budget>('budgets');
    await Hive.openBox<DebtLoan>('debt_loans');
    await Hive.openBox<FinancialGoal>('goals');
    await Hive.openBox<RecurringTransaction>('recurring_transactions');

    switch (activePersona) {
      case 'Bunda Cerdas':
        await _checkBundaCerdasTriggers();
        break;
      case 'Ayah Hebat':
        await _checkAyahHebatTriggers();
        break;
      case 'Gaya Hidup Kekinian':
        await _checkKekinianTriggers();
        break;
    }

    debugPrint("✅ Pengecekan notifikasi selesai.");
  }

  static String _getBulanName(int month) {
    const monthNames = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember"
    ];
    return monthNames[month - 1];
  }

  static Future<void> _checkAyahHebatTriggers() async {
    final now = DateTime.now();
    final transactionBox = Hive.box<Transaction>('transactions');
    final debtLoanBox = Hive.box<DebtLoan>('debt_loans');
    final goalBox = Hive.box<FinancialGoal>('goals');

    final lastIncome =
        transactionBox.values.where((t) => t.type == 'pemasukan').isNotEmpty
            ? transactionBox.values.where((t) => t.type == 'pemasukan').last
            : null;

    if (lastIncome != null &&
        lastIncome.nominal > 2000000 &&
        lastIncome.timestamp.isAfter(now.subtract(const Duration(days: 3)))) {
      await _notificationService.showNotification(
        id: _notifIdCounter++,
        title: 'Amunisi Telah Mendarat!',
        body:
            'Amunisi bulan ${_getBulanName(now.month)} telah mendarat! Saatnya alokasikan ke pos investasi dan kewajiban. Anda pemegang kendali! 💪',
      );
    }

    for (var debt in debtLoanBox.values) {
      if (debt.namaPihak.toLowerCase().contains("kpr") &&
          debt.jumlahPokok > 0) {
        final progress = debt.jumlahTerbayar / debt.jumlahPokok;
        if (progress >= 0.5 && progress < 0.51) {
          await _notificationService.showNotification(
            id: _notifIdCounter++,
            title: 'Milestone KPR Tercapai!',
            body:
                'Selamat! Cicilan KPR Anda sudah berjalan 50%! Setengah jalan menuju sertifikat di tangan. Terus semangat! 🏠',
            payload: 'debt_detail_screen:${debt.id}',
          );
        }
      }
    }

    for (var debt in debtLoanBox.values) {
      if (debt.namaPihak.toLowerCase().contains("asuransi jiwa") &&
          debt.tanggalJatuhTempo != null) {
        if (debt.tanggalJatuhTempo!.difference(now).inDays == 7) {
          await _notificationService.showNotification(
            id: _notifIdCounter++,
            title: 'Pengingat Premi Asuransi',
            body:
                'Jaga Payung Proteksi Keluarga Tetap Aktif! 🛡️ Premi asuransi jiwa Anda akan jatuh tempo dalam 7 hari.',
            payload: 'debt_detail_screen:${debt.id}',
          );
        }
      }
    }

    final danaDaruratGoal = goalBox.values.firstWhere(
        (g) => g.namaTujuan.toLowerCase().contains("dana darurat"),
        orElse: () => FinancialGoal.empty());
    if (danaDaruratGoal.id.isNotEmpty &&
        danaDaruratGoal.danaTerkumpul < danaDaruratGoal.targetNominal) {
      await _notificationService.showNotification(
        id: _notifIdCounter++,
        title: 'Update Dana Darurat',
        body:
            'Saat ini dana darurat Anda ${_formatCurrency.format(danaDaruratGoal.danaTerkumpul)}. Target ideal ${_formatCurrency.format(danaDaruratGoal.targetNominal)} sedikit lagi tercapai!',
      );
    }

    if (now.day == 1 &&
        (now.month == 1 ||
            now.month == 4 ||
            now.month == 7 ||
            now.month == 10)) {
      final danaPendidikanGoal = goalBox.values.firstWhere(
          (g) => g.namaTujuan.toLowerCase().contains("dana pendidikan"),
          orElse: () => FinancialGoal.empty());
      if (danaPendidikanGoal.id.isNotEmpty) {
        final progress = (danaPendidikanGoal.danaTerkumpul /
                danaPendidikanGoal.targetNominal *
                100)
            .toStringAsFixed(0);
        await _notificationService.showNotification(
          id: _notifIdCounter++,
          title: 'Laporan Dana Pendidikan',
          body:
              'Laporan Dana Pendidikan si Kakak: Target ${_formatCurrency.format(danaPendidikanGoal.targetNominal)} sudah tercapai $progress%. Konsistensi Anda adalah hadiah terbaik untuk masa depannya. 🎓',
        );
      }
    }
  }

  static Future<void> _checkBundaCerdasTriggers() async {
    final now = DateTime.now();
    final transactionBox = Hive.box<Transaction>('transactions');
    final budgetBox = Hive.box<Budget>('budgets');
    final debtLoanBox = Hive.box<DebtLoan>('debt_loans');

    final belanjaDapurBudget = budgetBox.values.firstWhere(
        (b) => b.kategori.toLowerCase().contains("belanja dapur"),
        orElse: () => Budget.empty());
    if (belanjaDapurBudget.id.isNotEmpty && now.day < 15) {
      final startOfMonth = DateTime(now.year, now.month, 1);
      final totalBelanjaDapur = transactionBox.values
          .where((t) =>
              t.kategori == belanjaDapurBudget.kategori &&
              t.timestamp.isAfter(startOfMonth))
          .fold(0.0, (sum, item) => sum + item.nominal);
      if (totalBelanjaDapur > (belanjaDapurBudget.totalAnggaran * 0.6)) {
        await _notificationService.showNotification(
          id: _notifIdCounter++,
          title: 'Anggaran Belanja Menipis!',
          body:
              'Bunda, anggaran belanja bulan ini sudah terpakai lebih dari setengah. Yuk, manfaatkan bahan yang ada di kulkas. Semangat! 💪',
        );
      }
    }

    for (var debt in debtLoanBox.values) {
      if (debt.namaPihak.toLowerCase().contains("spp") &&
          debt.tanggalJatuhTempo != null) {
        if (debt.tanggalJatuhTempo!.difference(now).inDays == 7) {
          await _notificationService.showNotification(
            id: _notifIdCounter++,
            title: 'Pengingat Pembayaran',
            body:
                'Jangan lupa, Bunda, pembayaran ${debt.namaPihak} sebesar ${_formatCurrency.format(debt.cicilanBulanan ?? debt.jumlahPokok)} jatuh tempo minggu depan. ✨',
            payload: 'debt_detail_screen:${debt.id}',
          );
        }
      }
    }

    final meTimeBudget = budgetBox.values.firstWhere(
        (b) => b.kategori.toLowerCase().contains("me-time"),
        orElse: () => Budget.empty());
    if (now.day > 15 && meTimeBudget.id.isNotEmpty) {
      final startOfMonth = DateTime(now.year, now.month, 1);
      final totalMeTime = transactionBox.values
          .where((t) =>
              t.kategori == meTimeBudget.kategori &&
              t.timestamp.isAfter(startOfMonth))
          .fold(0.0, (sum, item) => sum + item.nominal);
      if (totalMeTime == 0) {
        await _notificationService.showNotification(
          id: _notifIdCounter++,
          title: 'Waktunya Me-Time!',
          body:
              'Halo Bunda, jangan lupakan diri sendiri ya. Masih ada budget ${_formatCurrency.format(meTimeBudget.totalAnggaran)} untuk me-time bulan ini. You deserve it! 💖',
        );
      }
    }
  }

  static Future<void> _checkKekinianTriggers() async {
    final now = DateTime.now();
    final transactionBox = Hive.box<Transaction>('transactions');
    final budgetBox = Hive.box<Budget>('budgets');

    final nongkrongBudget = budgetBox.values.firstWhere(
        (b) => b.kategori.toLowerCase().contains("nongkrong"),
        orElse: () => Budget.empty());
    if (nongkrongBudget.id.isNotEmpty && now.day < 8) {
      final startOfMonth = DateTime(now.year, now.month, 1);
      final totalNongkrong = transactionBox.values
          .where((t) =>
              t.kategori == nongkrongBudget.kategori &&
              t.timestamp.isAfter(startOfMonth))
          .fold(0.0, (sum, item) => sum + item.nominal);
      if (totalNongkrong > (nongkrongBudget.totalAnggaran * 0.5)) {
        await _notificationService.showNotification(
          id: _notifIdCounter++,
          title: 'Budget Nongkrong Hampir Setengah!',
          body:
              'Woah, santai dulu, kawan! ☕ Baru minggu pertama, tapi budget nongkrongmu sudah setengah jalan. Mungkin coba bikin kopi di rumah minggu depan? 😉',
        );
      }
    }

    if (now.weekday == DateTime.sunday) {
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final weeklyExpenses = transactionBox.values
          .where((t) =>
              t.type == 'pengeluaran' && t.timestamp.isAfter(startOfWeek))
          .toList();
      if (weeklyExpenses.isNotEmpty) {
        final totalPengeluaran =
            weeklyExpenses.fold(0.0, (sum, item) => sum + item.nominal);
        final mostSpentCategory = _findMostSpentCategory(weeklyExpenses);
        await _notificationService.showNotification(
          id: _notifIdCounter++,
          title: 'Recap Mingguanmu!',
          body:
              'Recap mingguanmu sudah siap! Minggu ini kamu paling banyak keluar uang untuk $mostSpentCategory. Total pengeluaranmu ${_formatCurrency.format(totalPengeluaran)}. 📊',
        );
      }
    }

    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayExpenses = transactionBox.values.where((t) =>
        t.timestamp.year == yesterday.year &&
        t.timestamp.month == yesterday.month &&
        t.timestamp.day == yesterday.day &&
        t.type == 'pengeluaran');
    if (yesterdayExpenses.isEmpty) {
      await _notificationService.showNotification(
        id: _notifIdCounter++,
        title: 'YES! No-Spend Day!',
        body:
            'Kamu berhasil melewati \'No-Spend Day\' kemarin! Dompetmu berterima kasih. Pertahankan terus ya, kamu hebat! 🏆',
      );
    }

    final goalBox = Hive.box<FinancialGoal>('goals');
    for (var goal in goalBox.values) {
      if (goal.targetNominal > 0) {
        final progress = goal.danaTerkumpul / goal.targetNominal;
        if (progress >= 0.5 && progress < 0.51) {
          await _notificationService.showNotification(
            id: _notifIdCounter++,
            title: 'Setengah Jalan Tercapai!',
            body:
                'Setengah jalan menuju ${goal.namaTujuan}! Kamu sudah mengumpulkan ${_formatCurrency.format(goal.danaTerkumpul)}. Semangat sedikit lagi! 🏖️',
          );
        }
      }
    }

    final debtLoanBox = Hive.box<DebtLoan>('debt_loans');
    for (var debt in debtLoanBox.values) {
      if (debt.tanggalJatuhTempo != null) {
        final daysUntilDue = debt.tanggalJatuhTempo!.difference(now).inDays;
        if (daysUntilDue == 7 || daysUntilDue == 0) {
          await _notificationService.showNotification(
            id: _notifIdCounter++,
            title: 'Pengingat Tagihan',
            body: daysUntilDue == 7
                ? 'Satu minggu lagi menuju jatuh tempo ${debt.namaPihak}. Yuk, siapkan dananya dari sekarang biar nanti tenang. No stress! 😎'
                : 'Hari ini adalah hari terakhir untuk membayar ${debt.namaPihak}! Yuk, selesaikan sekarang juga biar nggak kena denda.',
            payload: 'debt_detail_screen:${debt.id}',
          );
        }
      }
    }
  }

  static String _findMostSpentCategory(List<Transaction> transactions) {
    if (transactions.isEmpty) return 'Lainnya';
    final Map<String, double> categoryTotals = {};
    for (var t in transactions) {
      categoryTotals[t.kategori] =
          (categoryTotals[t.kategori] ?? 0) + t.nominal;
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedCategories.first.key;
  }
}
