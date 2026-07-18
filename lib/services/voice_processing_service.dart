// lib/services/voice_processing_service.dart

import 'package:intl/intl.dart'; // Import yang hilang untuk DateFormat

/// Service untuk memproses voice input dan preprocessing teks
class VoiceProcessingService {
  // =========================================================================
  // >> KAMUS SINONIM LOKAL <<
  // Memetakan kata-kata spesifik/sinonim ke istilah standar
  // Ini dilakukan secara lokal untuk menghemat token Gemini
  // =========================================================================
  static const Map<String, String> _synonymMap = {
    'indomie': 'mie instan',
    'sarimi': 'mie instan',
    'supermi': 'mie instan',
    'kopi kenangan': 'kopi',
    'starbucks': 'kopi',
    'mcd': 'makanan cepat saji',
    'kfc': 'makanan cepat saji',
    'gopay': 'gopay', // Nama akun e-wallet
    'ovo': 'ovo', // Nama akun e-wallet
    'dana': 'dana', // Nama akun e-wallet
    'shopeepay': 'shopeepay', // Nama akun e-wallet
    'bca': 'bca', // Nama akun bank
    'mandiri': 'mandiri', // Nama akun bank
    'bni': 'bni', // Nama akun bank
    'bri': 'bri', // Nama akun bank
    'tunai': 'cash', // Akun tunai
    'dompet': 'cash', // Akus tunai
    'cash': 'cash', // Akun tunai
    'kartu kredit': 'kartu kredit', // Akun kartu kredit
    'kredit': 'kartu kredit', // Akun kartu kredit

    // Normalisasi ejaan umum
    'gajih': 'gaji',

    // Trigger umum transfer → ubah ke kata kunci 'transfer' agar AI konsisten
    'pindah': 'transfer',
    'pindahin': 'transfer',
    'kirim': 'transfer',
    'mutasi': 'transfer',
  };

  // =========================================================================
  // >> FUNGSI PREPROCESSING UTAMA <<
  // Fungsi ini akan mengubah kata-kata seperti "seribu" menjadi angka "1000"
  // dan memproses sinonim serta generalisasi kategori sebelum teks dikirim ke AI Gemini.
  // =========================================================================
  static String preprocessText(String text) {
    String processedText = text.toLowerCase();

    // 1. Preprocessing Sinonim
    processedText = _preprocessTextForSynonyms(processedText);

    // 2. Normalisasi kata angka nyambung untuk '...ribu'
    processedText = processedText.replaceAllMapped(
      RegExp(r'\b(satu|dua|tiga|empat|lima|enam|tujuh|delapan|sembilan)ribu\b'),
      (m) {
        final separated = '${m.group(1)} ribu';
        return separated;
      },
    );

    // 3. Penanganan Multiple Transaksi (jika ada "beli" berulang)
    final beliCount = 'beli'.allMatches(processedText).length;
    if (beliCount > 1) {
      final parts = processedText.split(RegExp(r'\s+beli\s+'));
      if (parts.length > 1) {
        final reformattedParts = <String>[];
        for (int i = 0; i < parts.length; i++) {
          if (i == 0) {
            reformattedParts.add(parts[i]);
          } else {
            reformattedParts.add('beli ${parts[i]}');
          }
        }
        processedText = reformattedParts.join(' | ');
      }
    }

    // 4. Penanganan Format Singkatan Angka (e.g., "2rb", "5jt", "1.5jt")
    processedText = processedText.replaceAllMapped(
        RegExp(r'(\d+[.,]?\d*)\s*(rb|ribu|k|jt|juta|m|mil|milyar)',
            caseSensitive: false), (match) {
      final numberPart = match.group(1)!.replaceAll(',', '.');
      final unitPart = match.group(2)!.toLowerCase();
      double number = double.tryParse(numberPart) ?? 0;
      double multiplier = 1;

      if (unitPart == 'rb' || unitPart == 'ribu' || unitPart == 'k') {
        multiplier = 1000;
      } else if (unitPart == 'jt' || unitPart == 'juta') {
        multiplier = 1000000;
      } else if (unitPart == 'm' || unitPart == 'mil' || unitPart == 'milyar') {
        multiplier = 1000000000;
      }

      final result = (number * multiplier).toInt().toString();
      return result;
    });

    // 5. Penanganan Format "Rp" dari Speech Recognition (e.g., "rp15.000", "rp 2.000")
    processedText = processedText.replaceAllMapped(
        RegExp(r'rp\s*(\d+)\.?(\d*)', caseSensitive: false), (match) {
      final mainNumber = match.group(1)!;
      final decimalPart = match.group(2) ?? '';
      final result = mainNumber + decimalPart;
      return result;
    });

    // 6. Konversi Kata Angka ke Nilai Numerik (e.g., "dua ribu" -> "2000")
    const Map<String, String> numberWords = {
      'lima puluh ribu': '50000',
      'enam puluh ribu': '60000',
      'tujuh puluh ribu': '70000',
      'delapan puluh ribu': '80000',
      'sembilan puluh ribu': '90000',
      'dua puluh lima ribu': '25000',
      'tiga puluh ribu': '30000',
      'empat puluh ribu': '40000',
      'lima belas ribu': '15000',
      'dua puluh ribu': '20000',
      'sepuluh ribu': '10000',
      'satu ribu': '1000',
      'dua ribu': '2000',
      'tiga ribu': '3000',
      'empat ribu': '4000',
      'lima ribu': '5000',
      'enam ribu': '6000',
      'tujuh ribu': '7000',
      'delapan ribu': '8000',
      'sembilan ribu': '9000',
      'seribu': '1000',
      'seratus ribu': '100000',
      'dua ratus ribu': '200000',
      'tiga ratus ribu': '300000',
      'empat ratus ribu': '400000',
      'lima ratus ribu': '500000',
      'enam ratus ribu': '600000',
      'tujuh ratus ribu': '700000',
      'delapan ratus ribu': '800000',
      'sembilan ratus ribu': '900000',
      'satu juta': '1000000',
      'dua juta': '2000000',
      'tiga juta': '3000000',
      'empat juta': '4000000',
      'lima juta': '5000000',
      'sepuluh juta': '10000000',
      'seratus': '100',
      'dua ratus': '200',
      'tiga ratus': '300',
      'empat ratus': '400',
      'lima ratus': '500',
      'enam ratus': '600',
      'tujuh ratus': '700',
      'delapan ratus': '800',
      'sembilan ratus': '900',
      'sepuluh': '10',
      'dua puluh': '20',
      'tiga puluh': '30',
      'empat puluh': '40',
      'lima puluh': '50',
      'enam puluh': '60',
      'tujuh puluh': '70',
      'delapan puluh': '80',
      'sembilan puluh': '90',
      'satu': '1',
      'dua': '2',
      'tiga': '3',
      'empat': '4',
      'lima': '5',
      'enam': '6',
      'tujuh': '7',
      'delapan': '8',
      'sembilan': '9',
    };

    final sortedEntries = numberWords.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));

    for (final entry in sortedEntries) {
      processedText =
          processedText.replaceAll(RegExp('\\b${entry.key}\\b'), entry.value);
    }

    // 7. Deteksi Konteks Angka dalam Kalimat (e.g., "bakso dua ribu")
    final itemNumberPattern =
        RegExp(r'(\w+)\s+(\d+)\s*(ribu|ratus|puluh)\b', caseSensitive: false);
    processedText = processedText.replaceAllMapped(itemNumberPattern, (match) {
      final item = match.group(1)!;
      final numberStr = match.group(2)!;
      final unit = match.group(3)?.toLowerCase() ?? '';
      double number = double.tryParse(numberStr) ?? 0;

      if (unit == 'ribu') number *= 1000;
      if (unit == 'ratus') number *= 100;
      if (unit == 'puluh') number *= 10;

      final result = '$item ${number.toInt()}';
      return result;
    });

    // 8. Heuristik split untuk single "beli" dengan dua item-angka (contoh: "beli cengek 1000 bawang 2000")
    final beliOnce = RegExp(r'\bbeli\b').allMatches(processedText).length == 1;
    if (beliOnce &&
        !processedText.contains(' | ') &&
        RegExp(r'\b\d+\b').allMatches(processedText).length >= 2) {
      final afterBeli = processedText.replaceFirst(
          RegExp(r'^\s*beli\s+', caseSensitive: false), '');
      final pairPattern = RegExp(
          r'([a-z0-9]+(?:\s+(?!dan\b|sama\b|lalu\b|terus\b)[a-z0-9]+){0,3})\s+(\d+)',
          caseSensitive: false);
      final pairs = pairPattern.allMatches(afterBeli).toList();

      if (pairs.length >= 2) {
        final parts = <String>[];
        for (final m2 in pairs) {
          final item = (m2.group(1) ?? '').trim();
          final num = (m2.group(2) ?? '').trim();
          if (item.isNotEmpty && num.isNotEmpty) {
            parts.add('beli $item $num');
          }
        }
        if (parts.length >= 2) {
          final reformatted = parts.join(' | ');
          processedText = reformatted;
        }
      }
    }

    // 9. Smart Inference untuk Angka yang Tidak Lengkap (e.g., "beli 2" -> "beli 2000")
    processedText = processedText.replaceAllMapped(
        RegExp(r'(\d)\s+(?=\d)'), (m) => m.group(1)!);
    final financialKeywords =
        RegExp(r'\b(beli|bayar|jual|dapat|terima|pinjam|ngutang|ngasih)\b');
    final hasExplicitNumber = RegExp(r'\b\d{3,}\b').hasMatch(processedText);
    final singleDigitPattern = RegExp(r'\b([1-9])\b');

    if (financialKeywords.hasMatch(processedText) && !hasExplicitNumber) {
      processedText =
          processedText.replaceAllMapped(singleDigitPattern, (match) {
        final digit = match.group(1)!;
        final digitValue = int.parse(digit);
        final result = '${digitValue}000'; // Asumsi ribu
        return result;
      });
    }

    // 10. Hapus "u" yang berdiri sendiri sebelum angka
    processedText = processedText.replaceAllMapped(
      RegExp(r'(\s)\bu\s*(\d+)'),
      (m) => '${m.group(1)}${m.group(2)}',
    );
    processedText = processedText.replaceAll(RegExp(r'^\bu\s*(\d+)'), r'\1');

    // 11. Peningkatan Pemahaman Tanggal Lisan

    processedText = _parseDateFromText(processedText);

    return processedText;
  }

  /// Memproses teks untuk mengganti sinonim dengan istilah standar.
  static String _preprocessTextForSynonyms(String text) {
    String processedText = text;
    final sortedEntries = _synonymMap.entries.toList()
      ..sort((a, b) => b.key.length
          .compareTo(a.key.length)); // Prioritaskan yang lebih panjang

    for (final entry in sortedEntries) {
      processedText =
          processedText.replaceAll(RegExp('\\b${entry.key}\\b'), entry.value);
    }
    return processedText;
  }

  /// Mengurai frasa tanggal lisan menjadi format yang lebih standar atau penanda waktu.
  /// Ini adalah implementasi awal, bisa diperluas untuk lebih banyak variasi.
  static String _parseDateFromText(String text) {
    String processedText = text;
    final now = DateTime.now();

    // "kemarin"
    if (processedText.contains('kemarin')) {
      final yesterday = now.subtract(const Duration(days: 1));
      processedText = processedText.replaceAll(
          'kemarin', DateFormat('yyyy-MM-dd').format(yesterday));
    }
    // "hari ini" (biasanya implisit, tapi bisa juga eksplisit)
    if (processedText.contains('hari ini')) {
      processedText = processedText.replaceAll(
          'hari ini', DateFormat('yyyy-MM-dd').format(now));
    }
    // "besok"
    if (processedText.contains('besok')) {
      final tomorrow = now.add(const Duration(days: 1));
      processedText = processedText.replaceAll(
          'besok', DateFormat('yyyy-MM-dd').format(tomorrow));
    }
    // "minggu lalu"
    if (processedText.contains('minggu lalu')) {
      final lastWeek = now.subtract(const Duration(days: 7));
      processedText = processedText.replaceAll(
          'minggu lalu', DateFormat('yyyy-MM-dd').format(lastWeek));
    }
    // "bulan depan"
    if (processedText.contains('bulan depan')) {
      final nextMonth = DateTime(now.year, now.month + 1, now.day);
      processedText = processedText.replaceAll(
          'bulan depan', DateFormat('yyyy-MM-dd').format(nextMonth));
    }
    // "tanggal [angka] [bulan]" (misal: "tanggal 15 oktober")
    final dateMonthPattern = RegExp(
        r'tanggal\s+(\d{1,2})\s+(januari|februari|maret|april|mei|juni|juli|agustus|september|oktober|november|desember)',
        caseSensitive: false);
    processedText = processedText.replaceAllMapped(dateMonthPattern, (match) {
      final day = match.group(1)!;
      final monthName = match.group(2)!.toLowerCase();
      final monthMap = {
        'januari': 1,
        'februari': 2,
        'maret': 3,
        'april': 4,
        'mei': 5,
        'juni': 6,
        'juli': 7,
        'agustus': 8,
        'september': 9,
        'oktober': 10,
        'november': 11,
        'desember': 12
      };
      final month = monthMap[monthName] ?? now.month;
      final year = now.year; // Asumsi tahun ini
      final parsedDate = DateTime(year, month, int.parse(day));
      return DateFormat('yyyy-MM-dd').format(parsedDate);
    });

    return processedText;
  }

  // Helper untuk memilih teks STT paling informatif
  static bool hasNumberInfo(String s) {
    final lower = s.toLowerCase();
    final regex = RegExp(
        r'(rp\s*\d|\b\d+\b|\brb\b|\bribu\b|\bjuta\b|\bmilyar\b|\bseribu\b|\bsatu ribu\b|\bdua ribu\b|\btiga ribu\b|\bempat ribu\b|\blima ribu\b|\benam ribu\b|\btujuh ribu\b|\bdelapan ribu\b|\bsembilan ribu\b|\bduaribu\b|\btigaribu\b)');
    return regex.hasMatch(lower);
  }

  static String selectBestSpeechCandidate(String finalText, String buffer) {
    final a = (finalText).trim();
    final b = (buffer).trim();

    if (a.isEmpty && b.isEmpty) return '';

    final aHas = hasNumberInfo(a);
    final bHas = hasNumberInfo(b);

    // Prioritas:
    // 1) Jika final mengandung angka dan buffer tidak → pilih final
    if (aHas && !bHas) return a;

    // 2) Jika final tidak mengandung angka, buffer mengandung angka:
    //    pakai buffer hanya bila masih kalimat yang sama (hindari "memory carry-over")
    if (!aHas && bHas) {
      return a; // Hindari "memory carry-over": jika final tidak ada angka, jangan warisi angka dari buffer
    }

    // 3) Jika keduanya mengandung angka → pilih yang lebih panjang (lebih informatif)
    if (aHas && bHas) {
      return a.length >= b.length ? a : b;
    }

    // 4) Jika tidak ada angka di keduanya → pilih final (lebih representatif status akhir)
    return a;
  }
}
