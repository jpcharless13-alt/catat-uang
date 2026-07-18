# BATCH A REPORT — TRANSAKSI & SALDO

**Tanggal:** 18 Juli 2026  
**Status:** COMPLETED — Build PASS, Tests 8/8 PASS, Committed

---

## Scope

Single canonical save path for transactions + account balance coordination.

## What Changed

### New Files
| File | Purpose |
|------|---------|
| `lib/services/transaction_service.dart` | Single source of truth for transaction CRUD + balance |
| `test/services/transaction_service_test.dart` | 8 unit tests |

### Modified Files
| File | Change |
|------|--------|
| `lib/screens/transaction_screen.dart` | Refactored _onSubmit to use TransactionService; added _onDelete; added delete button in AppBar |
| `lib/screens/transaction_list_screen.dart` | Removed duplicate save in _navigateToAdd and _navigateToEdit |
| `test/widget_test.dart` | Fixed broken default test |

## Before vs After

### Before (Problematic)
```
TransactionScreen._onSubmit()
├── box.add(transaction)          ← SAVE #1
├── _applyAccountBalance()        ← BALANCE #1
└── Navigator.pop(transaction)

transaction_list_screen._navigateToAdd()
├── box.add(result)               ← SAVE #2 DUPLICATE!
├── TransactionProcessingService.updateAccountBalances()  ← BALANCE #2 DUPLICATE!
├── TransactionProcessingService.updateFinancialGoalProgress()
├── TransactionProcessingService.updateDebtLoanPaymentStatus()
└── ApiService.createTransaction()
```

### After (Clean)
```
TransactionScreen._onSubmit()
├── TransactionService.create()
│   ├── box.add(transaction)      ← SINGLE SAVE
│   ├── _applyBalance()           ← SINGLE BALANCE UPDATE
│   └── rollback if balance fails
├── Navigator.pop(transaction)

transaction_list_screen._navigateToAdd()
├── Navigator.push(TransactionScreen)
└── (nothing else — TransactionScreen handles save)
```

## Tests (8/8 PASS)

| Test | Scenario | Expected | Result |
|------|----------|----------|--------|
| 1 | CREATE pengeluaran Rp12.345 dari Rp1.000.000 | Saldo Rp987.655 | ✅ PASS |
| 2 | CREATE pemasukan Rp100.000 | Saldo Rp1.100.000 | ✅ PASS |
| 3 | CREATE correct fields | id, kategori, fromAccountId | ✅ PASS |
| 4 | UPDATE 10.000→20.000 | Saldo Rp980.000 | ✅ PASS |
| 5 | UPDATE preserves count | Still 1 transaction | ✅ PASS |
| 6 | DELETE restores balance | Saldo Rp1.000.000 | ✅ PASS |
| 7 | DELETE non-existent | Returns false | ✅ PASS |
| 8 | Full cycle create→edit→delete | Original balance restored | ✅ PASS |

## Quality Gates

| Gate | Status |
|------|--------|
| dart format | ✅ (no changes needed) |
| flutter analyze | ✅ (0 new errors, all in pre-existing debug file) |
| flutter test | ✅ 8/8 passed |
| flutter build | ✅ APK built |
| diff review | ✅ No changes outside scope |
| git commit | ✅ Committed |

## Architecture Decision

**Local-first with sync (deferred):**
- Hive is source of truth for all data
- API calls are best-effort, non-blocking (fire-and-forget with error swallowing)
- Sync feature deferred to paid tier

## Delete Policy (Category)

**Decision: Archive** — hide category from picker, keep transactions intact. Not yet implemented (Batch B).

## Remaining (not in Batch A scope)

- Transaction UPDATE/DELETE via UI (code exists, needs manual QA)
- Category CRUD (Batch B)
- Account/Budget CRUD (Batch C)
- Cross-screen refresh for non-reactive screens
- Stats drill-down
