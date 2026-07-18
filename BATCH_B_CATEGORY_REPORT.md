# BATCH B REPORT — KATEGORI

**Tanggal:** 18 Juli 2026  
**Status:** COMPLETED — Build PASS, Tests 7/7 PASS, Committed

---

## What Changed

| File | Change |
|------|--------|
| `lib/models/category_model.dart` | Added `isArchived` field (HiveField 7, default false) |
| `lib/models/category_model.g.dart` | Updated adapter: read field 7 with backward compat (`?? false`) |
| `lib/screens/category_list_screen.dart` | ValueListenableBuilder (reactive), archive delete policy |
| `lib/screens/transaction_screen.dart` | Picker filters `!isArchived` |
| `test/services/category_service_test.dart` | 7 unit tests |

## Archive Policy (Implemented)

**Arsip** — kategori yang dihapus diarsipkan, bukan dihapus permanen:
- `isArchived = true` → kategori hilang dari picker dan list
- Transaksi lama yang pakai kategori itu tetap aman
- Data tidak pernah hilang dari Hive
- User bisa lihat pesan: "Transaksi lama tetap aman"

## Tests (7/7 PASS)

| Test | Scenario | Result |
|------|----------|--------|
| 1 | Create category | ✅ |
| 2 | Update category | ✅ |
| 3 | Archive (soft delete) — still in box, filtered from active | ✅ |
| 4 | Filter pemasukan returns only pemasukan | ✅ |
| 5 | Filter pengeluaran returns only pengeluaran | ✅ |
| 6 | Filter excludes archived | ✅ |
| 7 | Total count includes archived | ✅ |

## Regression

Transaction tests: 8/8 PASS ✅ (no regression from Category changes)
