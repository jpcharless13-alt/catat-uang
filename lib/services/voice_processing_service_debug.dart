import 'dart:convert';

/// Service untuk memproses voice input dan preprocessing teks
class VoiceProcessingService {
  // =========================================================================
  // >> FUNGSI PREPROCESSING ANGKA YANG DIPERBAIKI <<
  // Fungsi ini akan mengubah kata-kata seperti "seribu" menjadi angka "1000"
  // sebelum teks dikirim ke AI Gemini.
  // =========================================================================
  static String preprocessTextForNumbers(String text) {
    print("🔍 PREPROCESSING INPUT: '$text'");

    String processedText = text.toLowerCase();

    // 1.a Normalisasi kata angka nyambung untuk '...ribu'
    // Contoh umum dari speech: "duaribu", "tigaribu" → "dua ribu", "tiga ribu"
    processedText = processedText.replaceAllMapped(
      RegExp(r'\b(satu|dua|tiga|empat|lima|enam|tujuh|delapan|sembilan)ribu\b'),
      (m) {
        final combined = m.group(0)!;
        final separated = '${m.group(1)} ribu';
        print("🔧 GLUED '...ribu' NORMALIZATION: '$combined' → '$separated'");
        return separated;
      },
    );

    // 1. Penanganan Multiple Transaksi (jika ada "beli" berulang)
    // Ini tetap dipertahankan karena membantu AI memecah perintah
    final beliCount = 'beli'.allMatches(processedText).length;
    if (beliCount > 1) {
      print("🔧 MULTIPLE TRANSACTIONS DETECTED: $beliCount transaksi");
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
        print("🔧 REFORMATTED FOR MULTIPLE: '$processedText'");
      }
    }

    // 2. Penanganan Format Singkatan Angka (e.g., "2rb", "5jt", "1.5jt")
    // Lebih robust untuk menangani koma dan titik sebagai pemisah desimal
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
      print("🔧 ABBREVIATION CONVERSION: '${match.group(0)}' → '$result'");
      return result;
    });

    // 3. Penanganan Format "Rp" dari Speech Recognition (e.g., "rp15.000", "rp 2.000")
    // Menghapus "Rp" dan normalisasi angka
    processedText = processedText.replaceAllMapped(
        RegExp(r'rp\s*(\d+)\.?(\d*)', caseSensitive: false), (match) {
      final mainNumber = match.group(1)!;
      final decimalPart = match.group(2) ?? '';
      final result = mainNumber + decimalPart;
      print("🔧 RP FORMAT CONVERSION: '${match.group(0)}' → '$result'");
      return result;
    });

    // 4. Konversi Kata Angka ke Nilai Numerik (e.g., "dua ribu" -> "2000")
    // Mapping kata angka ke nilai numerik - urutan penting (yang panjang dulu)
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
      // Gunakan word boundary \b untuk memastikan hanya kata utuh yang cocok
      processedText =
          processedText.replaceAll(RegExp('\\b${entry.key}\\b'), entry.value);
      print("🔧 NUMBER WORD CONVERSION: '${entry.key}' → '${entry.value}'");
    }

    // 5. Deteksi Konteks Angka dalam Kalimat (e.g., "bakso dua ribu")
    // Ini harus dilakukan setelah konversi kata angka
    // Perbaikan: hanya ubah jika ada unit (ribu/ratus/puluh) untuk menghindari hilangnya spasi
    // (contoh: "sampo 1000 jadi" tidak menjadi "sampo 1000jadi")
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
      print("🔧 CONTEXTUAL NUMBER CONVERSION: '${match.group(0)}' → '$result'");
      return result;
    });

    // 5.b Heuristik split untuk single "beli" dengan dua item-angka (contoh: "beli cengek 1000 bawang 2000")
    // Jalankan hanya jika ada tepat satu "beli" dan minimal dua angka.
    final beliOnce = RegExp(r'\bbeli\b').allMatches(processedText).length == 1;

    // 5.c General multi-item split: "beli bawang 2000 cabe 2000 tomat 2000" -> beberapa transaksi
    // Jalankan lebih dulu agar kasus >2 item terpecah sebelum pola 2-item
    if (beliOnce &&
        !processedText.contains(' | ') &&
        RegExp(r'\b\d+\b').allMatches(processedText).length >= 2) {
      final afterBeli = processedText.replaceFirst(
          RegExp(r'^\s*beli\s+', caseSensitive: false), '');
      // Hindari mengambil connector sebagai bagian dari item (dan|sama|lalu|terus)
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
          print(
              "🔧 MULTI-ITEM SPLIT (N>2): '${processedText}' → '$reformatted'");
          processedText = reformatted;
        }
      }
    }

    if (beliOnce && RegExp(r'\b\d+\b').allMatches(processedText).length >= 2) {
      final twoItemsPattern = RegExp(
        r'\bbeli\s+([a-z0-9]+(?:\s+[a-z0-9]+){0,3})\s+(\d+)\s*(?:,?\s*(?:terus|sama|dan|lalu)?\s*)?([a-z0-9]+(?:\s+[a-z0-9]+){0,3})\s+(\d+)\b',
        caseSensitive: false,
      );
      final m = twoItemsPattern.firstMatch(processedText);
      if (m != null) {
        final item1 = (m.group(1) ?? '').trim();
        final num1 = (m.group(2) ?? '').trim();
        final item2 = (m.group(3) ?? '').trim();
        final num2 = (m.group(4) ?? '').trim();
        if (item1.isNotEmpty &&
            num1.isNotEmpty &&
            item2.isNotEmpty &&
            num2.isNotEmpty) {
          final reformatted = 'beli $item1 $num1 | beli $item2 $num2';
          print(
              "🔧 SINGLE-BELI TWO-ITEM SPLIT: '${processedText}' → '$reformatted'");
          processedText = reformatted;
        }
      }
    }

    // 5.c General multi-item split: "beli bawang 2000 cabe 2000 tomat 2000" -> beberapa transaksi
    // Jalankan hanya jika ada tepat satu "beli", minimal dua angka, dan belum di-split sebelumnya.
    if (beliOnce &&
        !processedText.contains(' | ') &&
        RegExp(r'\b\d+\b').allMatches(processedText).length >= 2) {
      // Ambil bagian setelah "beli"
      final afterBeli = processedText.replaceFirst(
          RegExp(r'^\s*beli\s+', caseSensitive: false), '');

      // Cari semua pasangan "<item words> <angka>"
      final pairPattern = RegExp(r'([a-z0-9]+(?:\s+[a-z0-9]+){0,3})\s+(\d+)',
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
          print(
              "🔧 MULTI-ITEM SPLIT (N>2): '${processedText}' → '$reformatted'");
          processedText = reformatted;
        }
      }
    }

    // 6. Smart Inference untuk Angka yang Tidak Lengkap (e.g., "beli 2" -> "beli 2000")
    // Lebih konservatif: hanya jika ada kata kunci finansial yang kuat
    // Normalisasi angka ber-spasi seperti "2 000" -> "2000" agar tidak salah diproses jadi "20000"
    processedText = processedText.replaceAllMapped(
        RegExp(r'(\d)\s+(?=\d)'), (m) => m.group(1)!);
    final financialKeywords =
        RegExp(r'\b(beli|bayar|jual|dapat|terima|pinjam|ngutang|ngasih)\b');
    // Jika sudah ada angka eksplisit >= 3 digit (mis. 2000, 15000), jangan lakukan smart inference
    final hasExplicitNumber = RegExp(r'\b\d{3,}\b').hasMatch(processedText);
    final singleDigitPattern = RegExp(r'\b([1-9])\b');

    if (financialKeywords.hasMatch(processedText) && !hasExplicitNumber) {
      processedText =
          processedText.replaceAllMapped(singleDigitPattern, (match) {
        final digit = match.group(1)!;
        final digitValue = int.parse(digit);
        final result = '${digitValue}000'; // Asumsi ribu
        print("🔧 SMART INFERENCE (ASSUMED THOUSANDS): '$digit' → '$result'");
        return result;
      });
    } else if (hasExplicitNumber) {
      print("🔧 SMART INFERENCE SKIPPED: explicit number detected.");
    }

    // Hapus "u" yang berdiri sendiri sebelum angka, tapi pertahankan spasi sekitarnya.
    // Contoh: "tahu u 2000" -> "tahu 2000" (tidak menempelkan kata sebelum/sesudah)
    processedText = processedText.replaceAllMapped(
      RegExp(r'(\s)\bu\s*(\d+)'),
      (m) => '${m.group(1)}${m.group(2)}',
    );
    // Jika "u" ada di awal kalimat sebelum angka: "u 2000" -> "2000"
    processedText = processedText.replaceAll(RegExp(r'^\bu\s*(\d+)'), r'\1');
    print("🔧 REMOVED standalone 'u' before number: '$processedText'");

    print("🔧 FINAL PROCESSED TEXT: '$processedText'");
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

    // Anggap masih satu kalimat jika salah satu mengawali yang lain

    // Prioritas:
    // 1) Jika final mengandung angka dan buffer tidak → pilih final
    if (aHas && !bHas) return a;

    // 2) Jika final tidak mengandung angka, buffer mengandung angka:
    //    pakai buffer hanya bila masih kalimat yang sama (hindari "memory carry-over")
    if (!aHas && bHas) {
      // Hindari "memory carry-over": jika final tidak ada angka, jangan warisi angka dari buffer
      return a;
    }

    // 3) Jika keduanya mengandung angka → pilih yang lebih panjang (lebih informatif)
    if (aHas && bHas) {
      return a.length >= b.length ? a : b;
    }

    // 4) Jika tidak ada angka di keduanya → pilih final (lebih representatif status akhir)
    return a;
  }
}
