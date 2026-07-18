# CRUD MATRIX — SOURCE & TEST — CATAT UANG

**Phase 1 Discovery**

---

## Legend
- ✅ = Implemented in source
- ❌ = Not found in source
- ⚠️ = Partial/has issues
- [TEST] = Has test file
- [NO TEST] = No test

---

## Core Modules

### Transaction (typeId=0)

| Operation | Source | Location | Method | Issues |
|-----------|--------|----------|--------|--------|
| CREATE | ✅ | transaction_screen.dart:167 | _onSubmit → box.add() | DUPLICATE in transaction_list_screen:140 |
| READ | ✅ | dashboard, stats, wallet, tx list | VLB on transactions box | Reactive ✅ |
| UPDATE | ✅ | transaction_screen.dart:213 | _onSubmit (edit mode) → box.put() | Uses _findAccountKey loop |
| DELETE | ❌ | — | — | **NOT IMPLEMENTED** |
| Persist | ✅ | Hive box | Survives restart | ✅ |
| Cross-screen | ✅ | Dashboard, Stats, Wallet, Budget | VLB reactive | ✅ |
| Balance sync | ⚠️ | 2 paths: _applyAccountBalance + TransactionProcessingService | DUPLICATE | Must consolidate |

### Account (typeId=3)

| Operation | Source | Location | Method | Issues |
|-----------|--------|----------|--------|--------|
| CREATE | ✅ | account_list_screen.dart | Via add_edit_account_screen | Hive put |
| READ | ✅ | dashboard, wallet, account_list | VLB + initState | AccountList NOT reactive |
| UPDATE | ✅ | account_list_screen.dart | Via add_edit_account_screen | Hive put |
| DELETE | ✅ | account_list_screen.dart | Hive delete | No policy for accounts with transactions |
| Persist | ✅ | Hive box | ✅ | |
| Cross-screen | ✅ | Dashboard, Wallet, TransactionPicker | VLB reactive | |

### Category (typeId=7)

| Operation | Source | Location | Method | Issues |
|-----------|--------|----------|--------|--------|
| CREATE | ✅ | category_list_screen.dart | Hive + API | Hive fallback added |
| READ | ✅ | category_list_screen, transaction_screen | initState + Hive | NOT reactive |
| UPDATE | ✅ | category_list_screen.dart | Via add_edit_category_screen | |
| DELETE | ⚠️ | category_list_screen.dart | Hive + API | No safe delete policy |
| Persist | ✅ | Hive box | ✅ | |
| Cross-screen | ⚠️ | Transaction picker reads categories | ✅ | Picker doesn't filter by type |

### Budget (typeId=1)

| Operation | Source | Location | Method | Issues |
|-----------|--------|----------|--------|--------|
| CREATE | ✅ | budget_screen.dart | Via add_edit_budget_screen | |
| READ | ✅ | budget_screen, dashboard | VLB reactive | ✅ |
| UPDATE | ✅ | budget_screen.dart | Via add_edit_budget_screen | |
| DELETE | ✅ | budget_screen.dart | | |
| Persist | ✅ | Hive box | ✅ | |
| Cross-screen | ✅ | Dashboard budget card | VLB | ✅ |
| Progress calc | ✅ | budget_screen.dart | Based on transactions | ✅ |

---

## Secondary Modules

### FinancialGoal (typeId=2)

| Operation | Source | Status |
|-----------|--------|--------|
| CREATE | ✅ financial_goals_screen | ✅ |
| READ | ✅ VLB + initState | ⚠️ Partial reactive |
| UPDATE | ✅ | ✅ |
| DELETE | ✅ | ✅ |
| Goal Records | ✅ goal_records box | ✅ |

### Wishlist (typeId=18)

| Operation | Source | Status |
|-----------|--------|--------|
| CREATE | ✅ wishlist_screen | ✅ |
| READ | ✅ VLB | ✅ |
| UPDATE | ✅ | ✅ |
| DELETE | ✅ | ✅ |
| Mark bought | ✅ | ✅ |

### Tagihan / Bills (via Tag model, typeId=12)

| Operation | Source | Status |
|-----------|--------|--------|
| CREATE | ✅ add_edit_tagihan_screen | ✅ |
| READ | ✅ | ✅ |
| UPDATE | ✅ | ✅ |
| DELETE | ✅ | ✅ |

### DebtLoan (typeId=6)

| Operation | Source | Status |
|-----------|--------|--------|
| CREATE | ✅ debt_detail_screen | ✅ |
| READ | ✅ VLB in dashboard | ✅ |
| UPDATE | ✅ | ✅ |
| DELETE | ✅ | ✅ |

### AccountBook (typeId=16)

| Operation | Source | Status |
|-----------|--------|--------|
| CREATE | ✅ add_edit_book_screen | ✅ |
| READ | ✅ book_list_screen | ✅ |
| UPDATE | ✅ | ✅ |
| DELETE | ✅ | ✅ |

### Tag (typeId=12)

| Operation | Source | Status |
|-----------|--------|--------|
| CREATE | ✅ | ✅ |
| READ | ✅ | ✅ |
| UPDATE | ✅ | ✅ |
| DELETE | ✅ | ✅ |

### UserPersona (typeId=15)

| Operation | Source | Status |
|-----------|--------|--------|
| READ | ✅ persona_service | ✅ |
| UPDATE | ✅ persona_selector_screen | ✅ |

### SaldoAmanConfig (typeId=8)

| Operation | Source | Status |
|-----------|--------|--------|
| READ | ✅ saldo_aman_screen | NOT reactive |
| UPDATE | ✅ saldo_aman_settings_screen | ✅ |

---

## Utility Operations

| Operation | Source | Status |
|-----------|--------|--------|
| Backup | ✅ backup_screen + backup_service | Upload to API |
| Restore | ✅ backup_screen | Download from API |
| Export CSV | ✅ export_screen | ✅ |
| Dummy Data | ✅ dummy_data_service | Issues: 30 days, stacking |

---

## Test Coverage

| Test File | Tests | Status |
|-----------|-------|--------|
| 01_smoke_test.dart | App launch | EXISTS |
| 02_auth_test.dart | Login flow | EXISTS |
| 03_navigation_test.dart | Tab navigation | EXISTS |
| 04_transaction_data_test.dart | Transaction data | EXISTS |
| 05_skip_auth_test.dart | Skip auth | EXISTS |
| 06_login_test.dart | Login | EXISTS |
| 07_navigation_test.dart | Navigation | EXISTS |
| 07_stats_open_test.dart | Stats open | EXISTS |
| 08_stats_back_test.dart | Stats back | EXISTS |
| 09_wallet_open_test.dart | Wallet open | EXISTS |

**Note:** These test files are in `catatuang-app` (test repo), not in `catatuang_app` (canonical). Need to verify if they can run against canonical project.

---

## Summary

| Module | Create | Read | Update | Delete | Reactive | Test |
|--------|--------|------|--------|--------|----------|------|
| Transaction | ✅⚠️ | ✅ | ✅ | ❌ | ✅ | ⚠️ |
| Account | ✅ | ✅⚠️ | ✅ | ✅ | ⚠️ | ❌ |
| Category | ✅ | ✅⚠️ | ✅ | ⚠️ | ❌ | ❌ |
| Budget | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| Goal | ✅ | ⚠️ | ✅ | ✅ | ⚠️ | ❌ |
| Wishlist | ✅ | ✅ | ✅ | ✅ | ⚠️ | ❌ |
| Tagihan | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| Debt/Loan | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| Book | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| Tag | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| Backup | ✅ | ✅ | — | — | — | ❌ |
| Export | ✅ | — | — | — | — | ❌ |
