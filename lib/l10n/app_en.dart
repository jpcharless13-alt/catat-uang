// lib/l10n/app_en.dart
// All strings in English

import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  // --- General ---
  @override String get appName => 'Catat Uang';
  @override String get ok => 'OK';
  @override String get cancel => 'Cancel';
  @override String get save => 'Save';
  @override String get delete => 'Delete';
  @override String get edit => 'Edit';
  @override String get add => 'Add';
  @override String get close => 'Close';
  @override String get retry => 'Retry';
  @override String get loading => 'Loading...';
  @override String get error => 'Error';
  @override String get success => 'Success';
  @override String get yes => 'Yes';
  @override String get no => 'No';
  @override String get confirm => 'Confirm';
  @override String get back => 'Back';
  @override String get search => 'Search';
  @override String get filter => 'Filter';
  @override String get all => 'All';
  @override String get none => 'None';

  // --- Navigation ---
  @override String get navHome => 'Home';
  @override String get navTransaction => 'Transactions';
  @override String get navBudget => 'Budget';
  @override String get navReport => 'Reports';
  @override String get navSettings => 'Settings';

  // --- Dashboard ---
  @override String get dashboardTitle => 'Dashboard';
  @override String get totalBalance => 'Total Balance';
  @override String get income => 'Income';
  @override String get expense => 'Expense';
  @override String get thisMonth => 'This Month';
  @override String get lastTransaction => 'Last Transaction';

  // --- Transactions ---
  @override String get transactionTitle => 'Transactions';
  @override String get addTransaction => 'Add Transaction';
  @override String get editTransaction => 'Edit Transaction';
  @override String get deleteTransaction => 'Delete Transaction';
  @override String get transactionType => 'Transaction Type';
  @override String get amount => 'Amount';
  @override String get category => 'Category';
  @override String get description => 'Description';
  @override String get date => 'Date';
  @override String get account => 'Account';
  @override String get transfer => 'Transfer';
  @override String get incomeLabel => 'Income';
  @override String get expenseLabel => 'Expense';
  @override String get noTransactions => 'No transactions yet';
  @override String get deleteTransactionConfirm => 'Are you sure you want to delete this transaction?';

  // --- Budget ---
  @override String get budgetTitle => 'Budget';
  @override String get addBudget => 'Add Budget';
  @override String get editBudget => 'Edit Budget';
  @override String get budgetAmount => 'Budget Amount';
  @override String get budgetSpent => 'Spent';
  @override String get budgetRemaining => 'Remaining';
  @override String get budgetExceeded => 'Budget Exceeded!';
  @override String get noBudgets => 'No budgets yet';

  // --- Accounts ---
  @override String get accountTitle => 'Accounts';
  @override String get addAccount => 'Add Account';
  @override String get editAccount => 'Edit Account';
  @override String get accountName => 'Account Name';
  @override String get accountBalance => 'Balance';
  @override String get noAccounts => 'No accounts yet';

  // --- Categories ---
  @override String get categoryTitle => 'Categories';
  @override String get addCategory => 'Add Category';
  @override String get editCategory => 'Edit Category';
  @override String get categoryName => 'Category Name';
  @override String get noCategories => 'No categories yet';

  // --- Saving Goals ---
  @override String get goalTitle => 'Saving Goals';
  @override String get addGoal => 'Add Goal';
  @override String get editGoal => 'Edit Goal';
  @override String get goalTarget => 'Target';
  @override String get goalProgress => 'Progress';
  @override String get noGoals => 'No saving goals yet';

  // --- Safe Balance ---
  @override String get safeBalanceTitle => 'Safe Balance';
  @override String get safeBalanceSettings => 'Safe Balance Settings';
  @override String get incomeDate => 'Payday';
  @override String get mandatoryBills => 'Mandatory Bills';
  @override String get savingsTarget => 'Savings Target';

  // --- Settings ---
  @override String get settingsTitle => 'Settings';
  @override String get persona => 'Persona';
  @override String get personaLabel => 'Insight & notification style';
  @override String get notificationPreview => 'Notification Preview';
  @override String get safeBalance => 'Safe Balance';
  @override String get theme => 'Theme';
  @override String get themeLight => 'Light';
  @override String get themeDark => 'Dark';
  @override String get themeSystem => 'Follow System';
  @override String get language => 'Language';
  @override String get languageIndonesian => 'Indonesia';
  @override String get languageEnglish => 'English';
  @override String get security => 'Security';
  @override String get biometricLock => 'Biometric Lock';
  @override String get biometricLockDesc => 'Lock app with fingerprint or Face ID';
  @override String get pinLock => 'PIN Lock';
  @override String get pinLockDesc => 'Lock app with 4-digit PIN';
  @override String get changePin => 'Change PIN';
  @override String get enterPin => 'Enter PIN';
  @override String get confirmPin => 'Confirm PIN';
  @override String get pinMismatch => 'PIN does not match';
  @override String get pinSetSuccess => 'PIN set successfully';
  @override String get backupRestore => 'Backup & Restore';
  @override String get backupNow => 'Backup Now';
  @override String get restoreBackup => 'Restore Backup';
  @override String get backupHistory => 'Backup History';
  @override String get about => 'About';
  @override String get version => 'Version';
  @override String get developer => 'Developer';
  @override String get contact => 'Contact';
  @override String get logout => 'Logout';
  @override String get logoutConfirm => 'Are you sure you want to logout?';

  // --- Lock Screen ---
  @override String get lockTitle => 'App Lock';
  @override String get touchSensor => 'Touch sensor to unlock';
  @override String get enterPinLabel => 'Enter PIN';
  @override String get useBiometric => 'Use Biometric';
  @override String get usePin => 'Use PIN';
  @override String get authFailed => 'Authentication failed';
  @override String get pinWrong => 'Wrong PIN, try again';

  // --- Backup ---
  @override String get backupTitle => 'Backup & Restore';
  @override String get backupUploading => 'Uploading...';
  @override String get backupSuccess => 'Backup successful!';
  @override String get backupFailed => 'Backup failed';
  @override String get restoreConfirm => 'All current data will be overwritten. Continue?';
  @override String get restoreSuccess => 'Restore successful!';
  @override String get restoreFailed => 'Restore failed';
  @override String get noBackups => 'No backups yet';
  @override String get backupInfo => 'Backup your data to the server for safety.';

  // --- Error ---
  @override String get networkError => 'Cannot connect to server';
  @override String get serverError => 'A server error occurred';
  @override String get unknownError => 'An unknown error occurred';
  @override String get tryAgain => 'Try again';
  @override String get errorOccurred => 'An error occurred';
}
