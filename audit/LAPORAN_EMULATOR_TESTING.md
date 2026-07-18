# LAPORAN EMULATOR & TESTING — CATAT UANG

**Tanggal:** 18 Juli 2026  
**Auditor:** Hermes Agent  
**Emulator:** Android Emulator (AVD: test_avd)

---

## 1. KONFIGURASI EMULATOR

### Setting Final
```
AVD: test_avd
Device: Pixel 6
OS: Android 14 (API 34)
Arch: x86_64
RAM: 4096MB
CPU: 4 cores
GPU: host (GTX 1050)
Resolution: 1080x1920 (override dari 1080x2400)
Boot anim: disabled
```

### Masalah Resolusi
| Percobaan | Resolusi | Hasil |
|-----------|----------|-------|
| 1 | 1080x2400 | ❌ Terlalu tinggi, kepanjangan di layar laptop |
| 2 | 1080x1920 | ✅ Pas |
| 3 | 1080x1600 | ❌ Terlalu kecil, UI berantakan |
| 4 | 1080x1920 (final) | ✅ Fix |

---

## 2. MASALAH EMULATOR

### 2.1 Laptop Hang
**Penyebab:** Emulator makan RAM 4GB + GPU, laptop keberatan.

**Yang terjadi:**
- Emulator boot → laptop freeze
- Force restart laptop
- Emulator process hilang

**Solusi:** Kurangi resource sementara (2 core 2GB), lalu balikin ke 4 core 4GB.

### 2.2 Emulator Mati Sendiri
**Penyebab:** Background process dari Hermes kadang terminated.

**Yang terjadi:**
- `proc_7b67cbd08f5f` exit code 1
- `proc_43abb8986188` exit code 0 (graceful)
- `proc_430993106d60` exit code 0 (graceful)
- `proc_6d792c19e9e7` exit code 0 (lite AVD)

**Solusi:** Restart emulator, pastikan tidak ada process lain yang makan resource.

### 2.3 Emulator Lemot
**Penyebab:** 
- 2 core 2GB terlalu lambat
- Boot time 5+ menit
- ADB timeout sering

**Solusi:** Kembali ke 4 core 4GB + GPU host.

### 2.4 Image Default Tidak Jalan
**Percobaan:** Install `system-images;android-34;default;x86_64` (tanpa Google APIs).

**Error:**
```
java.lang.NullPointerException: 
Attempt to invoke virtual method 
'void android.content.pm.PackageManagerInternal.freeStorage(...)' 
on a null object reference
```

**Solusi:** Kembali ke `system-images;android-34;google_apis;x86_64`.

### 2.5 ADB Timeout
**Penyebab:** Emulator belum fully boot, ADB command timeout.

**Yang terjadi:**
- `cmd: Can't find service: window` → emulator masih booting
- `uiautomator dump` timeout
- `install` timeout

**Solusi:** Tunggu `sys.boot_completed = 1` sebelum kirim ADB command.

---

## 3. MASALAH TESTING

### 3.1 Login Gagal Berulang
**Penyebab:** 
- Input field salah target (username masuk ke password atau sebaliknya)
- Keyboard tidak muncul
- Tab key tidak pindah field

**Yang terjadi:**
- Login screen muncul berkali-kali
- Register screen muncul (salah tap)
- Welcome screen muncul (token tidak tersimpan)

**Solusi:** Cek UI dump sebelum input, pastikan field target benar.

### 3.2 Token Tidak Tersimpan
**Penyebab:** 
- SharedPreferences file name: `FlutterSharedPreferences.xml` (capital F)
- Sebelumnya cari `flutter.SharedPreferences.xml` (salah)

**Yang terjadi:**
- Login berhasil (dashboard muncul)
- Tapi restart → welcome screen lagi

**Solusi:** Fix `auth_service.dart` + cek file name yang benar.

### 3.3 Category Tidak Muncul
**Penyebab:** 
- Backend `user_id = null` (JWT userId vs req.user.id)
- API return kosong

**Yang terjadi:**
- CREATE berhasil (snackbar sukses)
- Tapi list kosong
- Transaction picker kosong

**Solusi:** Fix auth middleware di VPS + Hive fallback di frontend.

### 3.4 Transaksi Tidak Muncul di List
**Penyebab:** 
- Kategori tidak benar-benar terpilih (UI bug)
- Atau transaksi tersimpan tapi tidak visible

**Yang terjadi:**
- Input amount 12.345 berhasil
- Pilih kategori AUDIT_KATEGORI_001 berhasil
- Tap Simpan berhasil
- Tapi transaksi tidak muncul di recent transactions

**Solusi:** Belum selesai (PARTIAL).

### 3.5 ADB Input Tidak Akurat
**Penyebab:** 
- Koordinat berubah setelah resolusi berubah
- NAF elements tidak punya content-desc
- Flutter rendering beda dari native Android

**Yang terjadi:**
- Tap salah field
- Text masuk ke field salah
- Button tidak ter-tap

**Solusi:** Cek UI dump sebelum setiap tap, gunakan bounds untuk hitung center.

---

## 4. RINGKASAN

### Berhasil
- ✅ Emulator jalan dengan 1080x1920
- ✅ App installed dan running
- ✅ Login works
- ✅ Category CRUD works (API + Hive)
- ✅ Akun CRUD works (Create, Read)
- ✅ Backend fixed (auth middleware)

### Gagal/Belum Selesai
- ❌ Transaksi CRUD: Create works, Read partial
- ❌ Update/Delete: Belum tested runtime
- ❌ 9 modul lain: Belum tested runtime
- ❌ Backup/Restore: Belum tested

### Masalah Teknis
- ⚠️ Laptop hang (resource heavy)
- ⚠️ Emulator mati sendiri (process terminated)
- ⚠️ ADB timeout (boot lambat)
- ⚠️ Image default bermasalah (NullPointerException)

---

## 5. REKOMENDASI

1. **Gunakan HP fisik** (Mi 9T Pro) untuk testing — lebih cepat dan stabil
2. **Kurangi resolusi** jika laptop tidak kuat (720x1280)
3. **Snapshot emulator** setelah boot untuk restart cepat
4. **Gunakan `-no-snapshot-load`** hanya saat pertama, lalu pakai snapshot
5. **Pisahkan testing** — jangan test semua modul sekaligus

---

**Dibuat oleh:** Hermes Agent  
**Tanggal:** 18 Juli 2026
