// lib/services/saldo_aman_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/safe_balance_model.dart';
import '../models/account_model.dart';

/// Level status belanja.
enum StatusLevel { aman, pikirUlang, janganDulu }

/// Hasil cek status belanja.
class SaldoAmanStatus {
  final StatusLevel level;
  final String message;
  final String detail;
  final int hariYangDipakai;
  final double sisaSetelahBeli;

  SaldoAmanStatus({
    required this.level,
    required this.message,
    required this.detail,
    required this.hariYangDipakai,
    required this.sisaSetelahBeli,
  });
}

/// Service untuk logika perhitungan Saldo Aman.
class SaldoAmanService {
  /// Hitung total tagihan yang belum dibayar.
  static double hitungTotalTagihan(List<Tagihan> tagihan) {
    return tagihan
        .where((t) => !t.sudahDibayar)
        .fold(0.0, (sum, t) => sum + t.nominal);
  }

  /// Hitung total saldo dari semua akun aktif.
  static double hitungTotalSaldo() {
    final accountsBox = Hive.box<Account>('accounts');
    return accountsBox.values
        .where((a) => a.isActive)
        .fold(0.0, (sum, a) => sum + a.saldoSaatIni);
  }

  /// Hitung uang fleksibel = total saldo - total tagihan - target tabungan.
  static double hitungUangFleksibel(
      double totalSaldo, double totalTagihan, double targetTabungan) {
    return totalSaldo - totalTagihan - targetTabungan;
  }

  /// Hitung hari tersisa sampai uang masuk berikutnya.
  /// Default 30 hari jika tidak diset.
  static int hitungHariTersisa(DateTime? tanggalMasukUang) {
    if (tanggalMasukUang == null) return 30;
    final now = DateTime.now();
    final diff = tanggalMasukUang.difference(now).inDays;
    return diff > 0 ? diff : 1;
  }

  /// Hitung batas harian = uang fleksibel / hari tersisa.
  static double hitungBatasHarian(double uangFleksibel, int hariTersisa) {
    if (hariTersisa <= 0) return 0;
    return uangFleksibel / hariTersisa;
  }

  /// Cek status belanja berdasarkan harga barang.
  static SaldoAmanStatus cekStatusBelanja(
    double hargaBarang,
    double uangFleksibel,
    int hariTersisa,
    double batasHarian,
  ) {
    final sisaSetelahBeli = uangFleksibel - hargaBarang;
    final hariYangDipakai =
        batasHarian > 0 ? (hargaBarang / batasHarian).ceil() : 999;

    if (sisaSetelahBeli < 0) {
      return SaldoAmanStatus(
        level: StatusLevel.janganDulu,
        message: 'Belum aman. Uangmu tidak cukup untuk beli ini.',
        detail:
            'Kurangi Rp${_formatRupiah(-sisaSetelahBeli)} dari pengeluaran lain.',
        hariYangDipakai: hariYangDipakai,
        sisaSetelahBeli: sisaSetelahBeli,
      );
    } else if (hariYangDipakai >= 3) {
      return SaldoAmanStatus(
        level: StatusLevel.pikirUlang,
        message: 'Ini setara $hariYangDipakai hari jatah fleksibelmu.',
        detail:
            'Sisa setelah beli: Rp${_formatRupiah(sisaSetelahBeli)} untuk $hariTersisa hari.',
        hariYangDipakai: hariYangDipakai,
        sisaSetelahBeli: sisaSetelahBeli,
      );
    } else {
      return SaldoAmanStatus(
        level: StatusLevel.aman,
        message:
            'Masih sisa Rp${_formatRupiah(sisaSetelahBeli)} setelah beli ini.',
        detail: 'Aman untuk ${hariTersisa - hariYangDipakai} hari ke depan.',
        hariYangDipakai: hariYangDipakai,
        sisaSetelahBeli: sisaSetelahBeli,
      );
    }
  }

  /// Cek apakah mode darurat aktif.
  static bool isModeDarurat(double batasHarian, int hariTersisa) {
    return batasHarian < 10000 || hariTersisa <= 3;
  }

  /// Buat rencana bertahan untuk mode darurat.
  static String buatRencanaDarurat(double uangFleksibel, int hariTersisa) {
    final perHari = uangFleksibel / hariTersisa;
    return 'Kamu punya Rp${_formatRupiah(uangFleksibel)} untuk $hariTersisa hari ke depan.\n'
        'Per hari: Rp${_formatRupiah(perHari)}\n\n'
        'Prioritaskan:\n'
        '✅ Makan: Rp${_formatRupiah(perHari * 0.5)}\n'
        '✅ Transport: Rp${_formatRupiah(perHari * 0.3)}\n'
        '❌ Nongkrong: tunda dulu\n'
        '❌ Belanja online: tunda dulu';
  }

  /// Format angka ke format Rupiah Indonesia (titik sebagai separator ribuan).
  static String _formatRupiah(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  /// Format rupiah yang bisa diakses dari luar.
  static String formatRupiah(double amount) => _formatRupiah(amount);
}
