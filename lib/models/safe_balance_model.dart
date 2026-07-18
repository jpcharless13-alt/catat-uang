// lib/models/safe_balance_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'safe_balance_model.g.dart';

/// Konfigurasi fitur Saldo Aman.
/// Menyimpan tanggal uang masuk, target tabungan, dan daftar tagihan wajib.
@HiveType(typeId: 8)
class SaldoAmanConfig extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime? tanggalMasukUang; // kapan uang masuk berikutnya

  @HiveField(2)
  final double targetTabungan; // target tabungan (opsional, default 0)

  @HiveField(3)
  final List<Tagihan> tagihanWajib; // daftar tagihan wajib

  @HiveField(4)
  final bool isActive; // apakah fitur aktif

  SaldoAmanConfig({
    required this.id,
    this.tanggalMasukUang,
    this.targetTabungan = 0,
    this.tagihanWajib = const [],
    this.isActive = true,
  });

  factory SaldoAmanConfig.empty() {
    return SaldoAmanConfig(
      id: const Uuid().v4(),
      tanggalMasukUang: null,
      targetTabungan: 0,
      tagihanWajib: [],
      isActive: true,
    );
  }

  SaldoAmanConfig copyWith({
    String? id,
    DateTime? tanggalMasukUang,
    double? targetTabungan,
    List<Tagihan>? tagihanWajib,
    bool? isActive,
  }) {
    return SaldoAmanConfig(
      id: id ?? this.id,
      tanggalMasukUang: tanggalMasukUang ?? this.tanggalMasukUang,
      targetTabungan: targetTabungan ?? this.targetTabungan,
      tagihanWajib: tagihanWajib ?? this.tagihanWajib,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Model untuk satu tagihan wajib.
@HiveType(typeId: 9)
class Tagihan {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nama; // misal: "Sewa Tempat", "Listrik"

  @HiveField(2)
  final double nominal;

  @HiveField(3)
  final DateTime? tanggalJatuhTempo;

  @HiveField(4)
  final bool sudahDibayar;

  Tagihan({
    required this.id,
    required this.nama,
    required this.nominal,
    this.tanggalJatuhTempo,
    this.sudahDibayar = false,
  });

  factory Tagihan.empty() {
    return Tagihan(
      id: const Uuid().v4(),
      nama: '',
      nominal: 0,
      tanggalJatuhTempo: null,
      sudahDibayar: false,
    );
  }

  Tagihan copyWith({
    String? id,
    String? nama,
    double? nominal,
    DateTime? tanggalJatuhTempo,
    bool? sudahDibayar,
  }) {
    return Tagihan(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      nominal: nominal ?? this.nominal,
      tanggalJatuhTempo: tanggalJatuhTempo ?? this.tanggalJatuhTempo,
      sudahDibayar: sudahDibayar ?? this.sudahDibayar,
    );
  }
}
