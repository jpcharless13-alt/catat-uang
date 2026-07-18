# TRANSACTION SAVE ROOT CAUSE

**Tanggal:** 18 Juli 2026  
**Status:** UNDER INVESTIGATION

---

## SAVE BUTTON HANDLER
- Tombol Simpan: `onPressed: _onSubmit` (line 429)
- Big Check Button: `onTap: _onSubmit` (line 672)
- Keduanya memanggil handler yang sama ✅

## CANONICAL SUBMIT HANDLER
```dart
Future<void> _onSubmit() async {  // SEBELUMNYA: void _onSubmit()
  final amount = _parsedAmount();
  debugPrint('TX_SAVE_STEP_01 button pressed, amount=$amount');
  // ... validation, create, save, pop
}
```

## BUG DITEMUKAN

### BUG-A: _onSubmit TIDAK ASYNC (FIXED)
```
SEBELUM: void _onSubmit() { ... await box.add(transaction); }
SESUDAH: Future<void> _onSubmit() async { ... await box.add(transaction); }
```
**Dampak:** `await` di sync function → Hive save tidak pernah selesai, Navigator.pop mungkin dipanggil sebelum save.

### BUG-B: SALAH FIELD NAME (FIXED)
```
SEBELUM: acc.saldoSaatIni -= t.amount;  // field 'amount' TIDAK ADA
SESUDAH: acc.saldoSaatIni -= t.nominal;  // field 'nominal' yang benar
```
**Dampak:** Saldo tidak pernah berubah karena field tidak ada.

### BUG-C: SIMPAN DI LUAR LAYAR (FIXED)
```
SEBELUM: Simpan di dalam SingleChildScrollView (scrollable)
SESUDAH: Simpan di persistentFooterButtons (sticky)
```
**Dampak:** Di 1080x1920, Simpan button harus scroll untuk terlihat.

## AMOUNT PARSING
```
_displayText: "8.888"
_rawAmount: "8.888"
replaceAll('.', '): "8888"
parsed: 8888.0
formatted: "Rp 8.888"
```
**Status:** PARSING BENAR

## HIVE MODEL
```
Transaction box: 'transactions'
Account box: 'accounts'
Field: nominal (double), kategori (String), type (String)
fromAccountId: String? (pengeluaran)
toAccountId: String? (pemasukan)
```

## RUNTIME VERIFICATION STATUS

### Verified via Code
- [x] _onSubmit async
- [x] Hive box name matches (transactions)
- [x] Account box name matches (accounts)
- [x] Field name: nominal (not amount)
- [x] Category filter by type exists
- [x] Simpan in persistentFooterButtons

### NOT Runtime Verified
- [ ] Transaction actually saves to Hive
- [ ] Account balance actually updates
- [ ] Transaction appears in list
- [ ] Dashboard saldo changes
- [ ] Stats changes
- [ ] Budget changes
- [ ] Persist after restart

### Blocker
ADB tap tidak akurat untuk Flutter widget di 1080x1920. Big check button (NAF element) menerima tap tapi _onSubmit tidak terpanggil (zero logs). Kemungkinan gesture conflict dengan SingleChildScrollView.

## FIX YANG DITERAPKAN

| # | Fix | File | Line |
|---|-----|------|------|
| 1 | _onSubmit async | transaction_screen.dart | 167 |
| 2 | t.amount → t.nominal (4x) | transaction_screen.dart | 255,263,278,286 |
| 3 | Simpan → persistentFooterButtons | transaction_screen.dart | 425-445 |
| 4 | Logging di _onSubmit | transaction_screen.dart | 169-230 |
| 5 | Hive save di TransactionScreen | transaction_screen.dart | 200-228 |
| 6 | Account balance update | transaction_screen.dart | 247-290 |

## ROLLBACK STRATEGY
```
TRANSACTION WRITE: Hive box.add()
ACCOUNT WRITE: accountBox.put() after balance change
ROLLBACK: Jika account write gagal, reverse transaction write
```

## REKOMENDASI

1. Test manual di emulator oleh bos (tap Simpan button yang sekarang sticky)
2. Atau buat integration test Flutter yang tidak依赖 ADB tap
3. Atau gunakan Flutter driver / patrol test

## STATUS
```
TRANSACTION CREATE: CODE FIXED, RUNTIME NOT VERIFIED
TRANSACTION HIVE SAVE: CODE FIXED, RUNTIME NOT VERIFIED
ACCOUNT BALANCE UPDATE: CODE FIXED, RUNTIME NOT VERIFIED
TRANSACTION LIST UPDATE: CODE FIXED, RUNTIME NOT VERIFIED
SAVE BUTTON: CODE FIXED, RUNTIME NOT VERIFIED
BIG CHECK BUTTON: CODE FIXED, RUNTIME NOT VERIFIED
```

---

**Dibuat oleh:** Hermes Agent  
**Tanggal:** 18 Juli 2026
