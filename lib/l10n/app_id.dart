// lib/l10n/app_id.dart
// Semua string dalam bahasa Indonesia

import 'app_localizations.dart';

class AppLocalizationsId extends AppLocalizations {
  // --- Umum ---
  @override String get appName => 'Catat Uang';
  @override String get ok => 'OK';
  @override String get cancel => 'Batal';
  @override String get save => 'Simpan';
  @override String get delete => 'Hapus';
  @override String get edit => 'Edit';
  @override String get add => 'Tambah';
  @override String get close => 'Tutup';
  @override String get retry => 'Coba Lagi';
  @override String get loading => 'Memuat...';
  @override String get error => 'Error';
  @override String get success => 'Berhasil';
  @override String get yes => 'Ya';
  @override String get no => 'Tidak';
  @override String get confirm => 'Konfirmasi';
  @override String get back => 'Kembali';
  @override String get search => 'Cari';
  @override String get filter => 'Filter';
  @override String get all => 'Semua';
  @override String get none => 'Tidak ada';

  // --- Navigasi ---
  @override String get navHome => 'Beranda';
  @override String get navTransaction => 'Transaksi';
  @override String get navBudget => 'Anggaran';
  @override String get navReport => 'Laporan';
  @override String get navSettings => 'Pengaturan';

  // --- Dashboard ---
  @override String get dashboardTitle => 'Dashboard';
  @override String get totalBalance => 'Total Saldo';
  @override String get income => 'Pemasukan';
  @override String get expense => 'Pengeluaran';
  @override String get thisMonth => 'Bulan Ini';
  @override String get lastTransaction => 'Transaksi Terakhir';

  // --- Transaksi ---
  @override String get transactionTitle => 'Transaksi';
  @override String get addTransaction => 'Tambah Transaksi';
  @override String get editTransaction => 'Edit Transaksi';
  @override String get deleteTransaction => 'Hapus Transaksi';
  @override String get transactionType => 'Tipe Transaksi';
  @override String get amount => 'Nominal';
  @override String get category => 'Kategori';
  @override String get description => 'Deskripsi';
  @override String get date => 'Tanggal';
  @override String get account => 'Akun';
  @override String get transfer => 'Transfer';
  @override String get incomeLabel => 'Pemasukan';
  @override String get expenseLabel => 'Pengeluaran';
  @override String get noTransactions => 'Belum ada transaksi';
  @override String get deleteTransactionConfirm => 'Yakin ingin menghapus transaksi ini?';

  // --- Budget ---
  @override String get budgetTitle => 'Anggaran';
  @override String get addBudget => 'Tambah Anggaran';
  @override String get editBudget => 'Edit Anggaran';
  @override String get budgetAmount => 'Jumlah Anggaran';
  @override String get budgetSpent => 'Terpakai';
  @override String get budgetRemaining => 'Sisa';
  @override String get budgetExceeded => 'Melebihi Anggaran!';
  @override String get noBudgets => 'Belum ada anggaran';

  // --- Akun ---
  @override String get accountTitle => 'Akun';
  @override String get addAccount => 'Tambah Akun';
  @override String get editAccount => 'Edit Akun';
  @override String get accountName => 'Nama Akun';
  @override String get accountBalance => 'Saldo';
  @override String get noAccounts => 'Belum ada akun';

  // --- Kategori ---
  @override String get categoryTitle => 'Kategori';
  @override String get addCategory => 'Tambah Kategori';
  @override String get editCategory => 'Edit Kategori';
  @override String get categoryName => 'Nama Kategori';
  @override String get noCategories => 'Belum ada kategori';

  // --- Target Tabungan ---
  @override String get goalTitle => 'Target Tabungan';
  @override String get addGoal => 'Tambah Target';
  @override String get editGoal => 'Edit Target';
  @override String get goalTarget => 'Target';
  @override String get goalProgress => 'Progress';
  @override String get noGoals => 'Belum ada target tabungan';

  // --- Saldo Aman ---
  @override String get safeBalanceTitle => 'Saldo Aman';
  @override String get safeBalanceSettings => 'Pengaturan Saldo Aman';
  @override String get incomeDate => 'Tanggal Gajian';
  @override String get mandatoryBills => 'Tagihan Wajib';
  @override String get savingsTarget => 'Target Tabungan';

  // --- Settings ---
  @override String get settingsTitle => 'Pengaturan';
  @override String get persona => 'Persona';
  @override String get personaLabel => 'Gaya bahasa insight & notifikasi';
  @override String get notificationPreview => 'Preview Notifikasi';
  @override String get safeBalance => 'Saldo Aman';
  @override String get theme => 'Tema';
  @override String get themeLight => 'Terang';
  @override String get themeDark => 'Gelap';
  @override String get themeSystem => 'Ikuti Sistem';
  @override String get language => 'Bahasa';
  @override String get languageIndonesian => 'Indonesia';
  @override String get languageEnglish => 'English';
  @override String get security => 'Keamanan';
  @override String get biometricLock => 'Kunci Biometric';
  @override String get biometricLockDesc => 'Kunci aplikasi dengan fingerprint atau Face ID';
  @override String get pinLock => 'Kunci PIN';
  @override String get pinLockDesc => 'Kunci aplikasi dengan PIN 4 digit';
  @override String get changePin => 'Ganti PIN';
  @override String get enterPin => 'Masukkan PIN';
  @override String get confirmPin => 'Konfirmasi PIN';
  @override String get pinMismatch => 'PIN tidak cocok';
  @override String get pinSetSuccess => 'PIN berhasil disimpan';
  @override String get backupRestore => 'Backup & Restore';
  @override String get backupNow => 'Backup Sekarang';
  @override String get restoreBackup => 'Restore Backup';
  @override String get backupHistory => 'Riwayat Backup';
  @override String get about => 'Tentang';
  @override String get version => 'Versi';
  @override String get developer => 'Developer';
  @override String get contact => 'Kontak';
  @override String get logout => 'Keluar';
  @override String get logoutConfirm => 'Yakin ingin keluar?';

  // --- Lock Screen ---
  @override String get lockTitle => 'Kunci Aplikasi';
  @override String get touchSensor => 'Sentuh sensor untuk membuka';
  @override String get enterPinLabel => 'Masukkan PIN';
  @override String get useBiometric => 'Gunakan Biometric';
  @override String get usePin => 'Gunakan PIN';
  @override String get authFailed => 'Autentikasi gagal';
  @override String get pinWrong => 'PIN salah, coba lagi';

  // --- Backup ---
  @override String get backupTitle => 'Backup & Restore';
  @override String get backupUploading => 'Mengupload...';
  @override String get backupSuccess => 'Backup berhasil!';
  @override String get backupFailed => 'Gagal backup';
  @override String get restoreConfirm => 'Semua data saat ini akan ditimpa. Lanjutkan?';
  @override String get restoreSuccess => 'Restore berhasil!';
  @override String get restoreFailed => 'Gagal restore';
  @override String get noBackups => 'Belum ada backup';
  @override String get backupInfo => 'Backup data Anda ke server untuk keamanan.';

  // --- Error ---
  @override String get networkError => 'Tidak dapat terhubung ke server';
  @override String get serverError => 'Terjadi kesalahan pada server';
  @override String get unknownError => 'Terjadi kesalahan tidak diketahui';
  @override String get tryAgain => 'Coba lagi';
  @override String get errorOccurred => 'Terjadi kesalahan';
}
