// lib/l10n/app_localizations.dart

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_id.dart';
import 'app_en.dart';

/// Abstraksi untuk semua string di aplikasi.
/// Akses via `AppLocalizations.of(context)`.
abstract class AppLocalizations {
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizationsId();
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<Object>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  // --- Umum ---
  String get appName;
  String get ok;
  String get cancel;
  String get save;
  String get delete;
  String get edit;
  String get add;
  String get close;
  String get retry;
  String get loading;
  String get error;
  String get success;
  String get yes;
  String get no;
  String get confirm;
  String get back;
  String get search;
  String get filter;
  String get all;
  String get none;

  // --- Navigasi ---
  String get navHome;
  String get navTransaction;
  String get navBudget;
  String get navReport;
  String get navSettings;

  // --- Dashboard ---
  String get dashboardTitle;
  String get totalBalance;
  String get income;
  String get expense;
  String get thisMonth;
  String get lastTransaction;

  // --- Transaksi ---
  String get transactionTitle;
  String get addTransaction;
  String get editTransaction;
  String get deleteTransaction;
  String get transactionType;
  String get amount;
  String get category;
  String get description;
  String get date;
  String get account;
  String get transfer;
  String get incomeLabel;
  String get expenseLabel;
  String get noTransactions;
  String get deleteTransactionConfirm;

  // --- Budget ---
  String get budgetTitle;
  String get addBudget;
  String get editBudget;
  String get budgetAmount;
  String get budgetSpent;
  String get budgetRemaining;
  String get budgetExceeded;
  String get noBudgets;

  // --- Akun ---
  String get accountTitle;
  String get addAccount;
  String get editAccount;
  String get accountName;
  String get accountBalance;
  String get noAccounts;

  // --- Kategori ---
  String get categoryTitle;
  String get addCategory;
  String get editCategory;
  String get categoryName;
  String get noCategories;

  // --- Tujuan Keuangan ---
  String get goalTitle;
  String get addGoal;
  String get editGoal;
  String get goalTarget;
  String get goalProgress;
  String get noGoals;

  // --- Saldo Aman ---
  String get safeBalanceTitle;
  String get safeBalanceSettings;
  String get incomeDate;
  String get mandatoryBills;
  String get savingsTarget;

  // --- Settings ---
  String get settingsTitle;
  String get persona;
  String get personaLabel;
  String get notificationPreview;
  String get safeBalance;
  String get theme;
  String get themeLight;
  String get themeDark;
  String get themeSystem;
  String get language;
  String get languageIndonesian;
  String get languageEnglish;
  String get security;
  String get biometricLock;
  String get biometricLockDesc;
  String get pinLock;
  String get pinLockDesc;
  String get changePin;
  String get enterPin;
  String get confirmPin;
  String get pinMismatch;
  String get pinSetSuccess;
  String get backupRestore;
  String get backupNow;
  String get restoreBackup;
  String get backupHistory;
  String get about;
  String get version;
  String get developer;
  String get contact;
  String get logout;
  String get logoutConfirm;

  // --- Lock Screen ---
  String get lockTitle;
  String get touchSensor;
  String get enterPinLabel;
  String get useBiometric;
  String get usePin;
  String get authFailed;
  String get pinWrong;

  // --- Backup ---
  String get backupTitle;
  String get backupUploading;
  String get backupSuccess;
  String get backupFailed;
  String get restoreConfirm;
  String get restoreSuccess;
  String get restoreFailed;
  String get noBackups;
  String get backupInfo;

  // --- Error ---
  String get networkError;
  String get serverError;
  String get unknownError;
  String get tryAgain;
  String get errorOccurred;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['id', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    switch (locale.languageCode) {
      case 'en':
        return AppLocalizationsEn();
      case 'id':
      default:
        return AppLocalizationsId();
    }
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
