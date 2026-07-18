// lib/services/gemini_service.dart
// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../models/account_model.dart'; // Import model Account
import '../models/debt_loan_model.dart'; // Import model DebtLoan
import '../models/category_model.dart'; // Import model Category

class GeminiService {
  static Future<Map<String, dynamic>> sendRequest({
    required String teks,
    required List<Transaction> transaksi,
    required List<Account> accounts, // Tambahkan daftar akun
    required List<DebtLoan> debtLoans, // Tambahkan daftar utang/piutang master
    required List<Category> categories, // Tambahkan daftar kategori
    required String activeMode,
    required String defaultAccountId, // Akun default untuk pengeluaran
    required String defaultIncomeAccountId, // Akun default untuk pemasukan
  }) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      return {"error": "API Key tidak ditemukan di .env"};
    }

    // Konteks untuk AI
    final daftarUtangMaster = debtLoans
        .where((dl) => dl.tipe == 'utang')
        .map((dl) => '${dl.namaPihak} (ID: ${dl.id})')
        .join('\n');
    final daftarPiutangMaster = debtLoans
        .where((dl) => dl.tipe == 'piutang')
        .map((dl) => '${dl.namaPihak} (ID: ${dl.id})')
        .join('\n');

    final daftarAkun =
        accounts.map((a) => '${a.namaAkun} (ID: ${a.id})').join('\n');

    final daftarKategori = categories
        .map((c) =>
            '${c.namaKategori} (ID: ${c.id}, Tipe Default: ${c.tipeDefault})')
        .join('\n');

    final konteksTransaksiTerakhir = transaksi
        .take(5)
        .map((t) =>
            '- ${DateFormat('d MMM yyyy').format(t.timestamp)}: ${t.type} ${t.kategori} ${t.nominal}')
        .join('\n');

    // ================== LOGGING UNTUK DEBUG ==================
    print("--- [Gemini Service] Memulai Request ---");
    print("Mode Aktif: $activeMode");
    // ========================================================

    // Pilih prompt berdasarkan mode
    final String promptPath = (activeMode == 'tanya')
        ? 'assets/pencatatan_prompt_tanya.txt'
        : 'assets/pencatatan_prompt_catat.txt';

    // ================== LOGGING UNTUK DEBUG ==================
    print("Memuat prompt dari: $promptPath");
    // ========================================================

    final String masterPrompt = await rootBundle.loadString(promptPath);

    List<Map<String, dynamic>> tools = (activeMode == 'catat')
        ? [
            {"function_declarations": _getToolDeclarations()}
          ]
        : [];

    String finalPrompt = masterPrompt
        .replaceFirst('[DAFTAR_PIUTANG_AKTIF]',
            daftarPiutangMaster.isEmpty ? '(tidak ada)' : daftarPiutangMaster)
        .replaceFirst('[DAFTAR_UTANG_AKTIF]',
            daftarUtangMaster.isEmpty ? '(tidak ada)' : daftarUtangMaster)
        .replaceFirst('[DAFTAR_AKUN_PENGGUNA]',
            daftarAkun.isEmpty ? '(tidak ada)' : daftarAkun)
        .replaceFirst('[DAFTAR_KATEGORI_PENGGUNA]',
            daftarKategori.isEmpty ? '(tidak ada)' : daftarKategori)
        .replaceFirst(
            '[KONTEKS_TRANSAKSI_TERAKHIR]',
            konteksTransaksiTerakhir.isEmpty
                ? '(tidak ada)'
                : konteksTransaksiTerakhir)
        .replaceFirst('[DEFAULT_ACCOUNT_ID]', defaultAccountId)
        .replaceFirst('[DEFAULT_INCOME_ACCOUNT_ID]', defaultIncomeAccountId)
        .replaceFirst('[PERINTAH_PENGGUNA]', teks.trim());

    // ================== LOGGING UNTUK DEBUG ==================
    print("Input Teks Pengguna: $teks");
    // print("Final Prompt (sebagian): ${finalPrompt.substring(0, 250)}..."); // Cetak sebagian kecil prompt untuk verifikasi
    // ========================================================

    final apiBody = <String, dynamic>{
      "contents": [
        {
          "parts": [
            {"text": finalPrompt}
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.1,
        "topP": 0.9,
        "topK": 40,
        "maxOutputTokens": 512
      }
    };

    if (tools.isNotEmpty) {
      apiBody["tools"] = tools;
      apiBody["toolConfig"] = {
        "functionCallingConfig": {"mode": "ANY"}
      };
    }

    for (int i = 0; i < 3; i++) {
      try {
        final url = Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent?key=$apiKey');
        final response = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: json.encode(apiBody),
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          // ================== LOGGING UNTUK DEBUG ==================
          print("--- [Gemini Service] Respon Diterima ---");
          print("Raw Response Body: ${response.body}");
          // ========================================================
          if ((data['candidates'] as List?)?.isNotEmpty ?? false) {
            final candidate = data['candidates'][0];
            if (candidate['finishReason'] == 'SAFETY') {
              return {"error": "Permintaan diblokir demi keamanan."};
            }
            if (candidate['content']?['parts'] != null) {
              return {
                "parts": candidate['content']['parts'],
                "raw_response": data
              };
            }
          }
          return {"error": "AI tidak memberikan jawaban."};
        } else if (response.statusCode >= 500) {
          if (i < 2) await Future.delayed(const Duration(seconds: 2));
          continue;
        } else {
          final error = json.decode(response.body);
          // ================== LOGGING UNTUK DEBUG ==================
          print("--- [Gemini Service] Error Diterima ---");
          print("Error Body: ${response.body}");
          // ========================================================
          return {"error": "Gemini Error: ${error['error']['message']}"};
        }
      } catch (e) {
        if (i < 2) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        // ================== LOGGING UNTUK DEBUG ==================
        print("--- [Gemini Service] Exception Terjadi ---");
        print("Exception: $e");
        // ========================================================
        return {"error": "Koneksi gagal setelah 3 percobaan: $e"};
      }
    }

    return {"error": "Permintaan gagal setelah 3 percobaan."};
  }

  static List<Map<String, dynamic>> _getToolDeclarations() {
    return [
      {
        "name": "catatTransaksi",
        "description":
            "Mencatat satu transaksi keuangan standar seperti pemasukan atau pengeluaran.",
        "parameters": {
          "type": "OBJECT",
          "properties": {
            "type": {
              "type": "STRING",
              "description": "Tipe transaksi: 'pemasukan' atau 'pengeluaran'"
            },
            "kategori": {
              "type": "STRING",
              "description":
                  "Kategori transaksi (contoh: 'Makanan & Minuman', 'Gaji')"
            },
            "nominal": {
              "type": "NUMBER",
              "description": "Jumlah nominal transaksi"
            },
            "deskripsi": {
              "type": "STRING",
              "description": "Deskripsi singkat transaksi (item spesifik)"
            },
            "debtLoanId": {
              "type": "STRING",
              "description":
                  "ID DebtLoan jika transaksi ini adalah pembayaran/penerimaan utang/piutang yang sudah ada (opsional)"
            },
            "fromAccountId": {
              "type": "STRING",
              "description":
                  "ID akun asal uang (opsional, gunakan default jika tidak disebutkan)"
            },
            "toAccountId": {
              "type": "STRING",
              "description":
                  "ID akun tujuan uang (opsional, gunakan default jika tidak disebutkan)"
            },
            "linkedGoalId": {
              "type": "STRING",
              "description":
                  "ID FinancialGoal jika transaksi ini terkait dengan tujuan finansial (opsional)"
            },
            "timestamp": {
              "type": "STRING",
              "description":
                  "Tanggal dan waktu transaksi dalam format ISO 8601 (yyyy-MM-ddTHH:mm:ss.SSSZ)"
            },
          },
          "required": ["type", "kategori", "nominal", "deskripsi"]
        }
      },
      {
        "name": "transferAntarAkun",
        "description":
            "Melakukan transfer antar akun (mencatat pengeluaran dari akun sumber dan pemasukan ke akun tujuan).",
        "parameters": {
          "type": "OBJECT",
          "properties": {
            "dariAkun": {
              "type": "STRING",
              "description": "Nama atau ID akun sumber (from)"
            },
            "keAkun": {
              "type": "STRING",
              "description": "Nama atau ID akun tujuan (to)"
            },
            "nominal": {
              "type": "NUMBER",
              "description": "Jumlah nominal yang ditransfer"
            }
          },
          "required": ["dariAkun", "keAkun", "nominal"]
        }
      },
      {
        "name": "catatUtangPiutang",
        "description": "Mencatat entitas utang atau piutang baru.",
        "parameters": {
          "type": "OBJECT",
          "properties": {
            "namaPihak": {
              "type": "STRING",
              "description":
                  "Nama orang atau entitas yang terlibat utang/piutang"
            },
            "tipe": {
              "type": "STRING",
              "description":
                  "Tipe: 'utang' (Anda berutang) atau 'piutang' (orang lain berutang ke Anda)"
            },
            "jumlahPokok": {
              "type": "NUMBER",
              "description": "Total jumlah pinjaman awal"
            },
            "deskripsi": {
              "type": "STRING",
              "description":
                  "Deskripsi tambahan tentang utang/piutang (opsional)"
            },
            "tanggalMulai": {
              "type": "STRING",
              "description":
                  "Tanggal mulai dalam format ISO 8601 (yyyy-MM-ddTHH:mm:ss.SSSZ)"
            },
            "tanggalJatuhTempo": {
              "type": "STRING",
              "description":
                  "Tanggal jatuh tempo dalam format ISO 8601 (opsional)"
            },
            "cicilanBulanan": {
              "type": "NUMBER",
              "description": "Jumlah cicilan per bulan jika dicicil (opsional)"
            },
            "tenorBulan": {
              "type": "NUMBER",
              "description":
                  "Jumlah bulan tenor cicilan jika dicicil (opsional)"
            }
          },
          "required": ["namaPihak", "tipe", "jumlahPokok", "tanggalMulai"]
        }
      }
    ];
  }
}
