# PLANNING STABILISASI SOURCE CODE — CATAT UANG

**Phase 0 & Phase 1 Complete**  
**Tanggal:** 18 Juli 2026  
**Status:** PLANNING — belum ada perubahan production code

---

## PHASE 0: CANONICAL PROJECT

```
PROJECT ROOT: D:\edun assistant\catatuang_app
BRANCH: clean-main
COMMIT: 185ad7d Catat Uang v1.0 - Flutter app (clean)
GIT REMOTE: https://edunpisan:***@github.com/edunpisan/catat-uang.git
APPLICATION ID: com.catatuang.catatuang_app
FLUTTER VERSION: 3.32.5 (stable)
DART VERSION: 3.8.1 (stable)
PUBSPEC NAME: catat_uang
VERSION: 1.0.0+1
```

### Other copies found

| Project | Type | Status |
|---------|------|--------|
| `D:\edun assistant\catatuang-app` | Test-only repo (no lib/, no android/) | OBSOLETE — 172 dart test files, branch `main`, commit `61eb590` |

### Git Status
- **534 untracked files** — entire project is untracked in git (`?? ./`)
- **0 modified files** — no staged changes (because nothing is tracked)
- **No commits beyond initial** — only `185ad7d` on `clean-main`

### Baseline Diff
- No diff against commit (everything is untracked)
- All source changes from previous sessions are uncommitted

---

## PHASE 1: DISCOVERY & ARCHITECTURE

### 1. Navigation Map

**Named Routes (main.dart):**
| Route | Screen |
|-------|--------|
| `/welcome` | WelcomeScreen |
| `/login` | LoginScreen |
| `/register` | RegisterScreen |
| `/onboarding` | OnboardingWizardScreen |
| `/home` | MainScaffold (Dashboard) |
| `/dashboard` | DashboardScreen |
| `/statistics` | StatisticsScreen |
| `/wallet` | WalletScreen |
| `/budget` | BudgetScreen |
| `/calendar` | CalendarScreen |
| `/transactions` | TransactionListScreen |
| `/goals` | FinancialGoalsScreen |
| `/wishlist` | WishlistScreen |
| `/settings` | SettingsScreen |
| `/saldo-aman` | SaldoAmanScreen |
| `/catat` | TransactionScreen |

**Bottom Navigation (MainScaffold):**
- Home (index 0) → DashboardScreen
- Stats (index 1) → StatisticsScreen
- FAB → TransactionScreen (push, not named route)
- Wallet (index 2) → WalletScreen
- More (index 3) → SettingsScreen

**Back Behavior:**
- PopScope intercepts: if not on Home, go to Home; if on Home, minimize app
- TransactionScreen: `Navigator.pop(transaction)` returns result to caller

---

### 2. Data Model Map

| Model | typeId | Key Fields | HiveField Count |
|-------|--------|------------|-----------------|
| Transaction | 0 | id, type, kategori, nominal, deskripsi, timestamp, fromAccountId, toAccountId, tags, linkedGoalId, bookId, recurringId | 16 |
| Budget | 1 | id, kategori, totalAnggaran, periode, tanggalMulai, userId | 14 |
| FinancialGoal | 2 | id, namaTujuan, targetNominal, danaTerkumpul, targetTanggal | 10 |
| Account | 3 | id, userId, namaAkun, tipeAkun, saldoAwal, saldoSaatIni, isActive, accountType, icon | 10 |
| RecurringTransaction | 4 | id, userId, type, kategori, nominal, deskripsi, frekuensi | 14 |
| DebtLoan | 6 | id, userId, namaPihak, tipe, jumlahPokok, jumlahTerbayar | 11 |
| Category | 7 | id, userId, namaKategori, tipeDefault, ikon, isUserDefined | 8 |
| SaldoAmanConfig | 8 | id, targetTabungan, tagihanWajib, isActive | 5 |
| Tag | 12 | id, userId, nama, isPinned | 6 |
| UserPersona | 15 | id, userId, personaType | 6 |
| AccountBook | 16 | id, userId, nama, icon, isDefault | 9 |
| CategoryGroup | 17 | id, userId, nama, icon, tipe | 6 |
| Wishlist | 18 | id, userId, nama, targetHarga, status | 9 |
| GoalRecord | 19 | id, userId, goalId, nominal | 6 |

**ALL models have `final` fields — immutable objects. MUST use `copyWith()` for updates.**

---

### 3. Hive Box Map

| Box Name | Model | Opened In | Read By (count) | Write Paths |
|----------|-------|-----------|-----------------|-------------|
| `transactions` | Transaction | main.dart, data_storage_manager | 22 screens/services | transaction_screen, transaction_list_screen, dummy_data_service |
| `accounts` | Account | main.dart, data_storage_manager | 17 screens/services | transaction_screen, account_list_screen, onboarding, dummy_data |
| `categories` | Category | main.dart, data_storage_manager | 7 screens/services | category_list_screen, dummy_data_service |
| `budgets` | Budget | main.dart, data_storage_manager | 7 screens/services | budget_screen, dummy_data_service |
| `goals` | FinancialGoal | main.dart, data_storage_manager | 7 screens/services | financial_goals_screen, dummy_data_service |
| `debt_loans` | DebtLoan | main.dart, data_storage_manager | 8 screens/services | debt_detail_screen, dummy_data |
| `goal_records` | GoalRecord | main.dart | 2 screens/services | financial_goals_screen, dummy_data |
| `wishlists` | Wishlist | main.dart | 2 screens/services | wishlist_screen, dummy_data |
| `recurring_transactions` | RecurringTransaction | main.dart, data_storage_manager | 3 screens/services | catat/data_storage_manager |
| `saldo_aman` | SaldoAmanConfig | main.dart | 6 screens/services | saldo_aman_settings, dummy_data |
| `account_books` | AccountBook | main.dart | 1 screen | transaction_screen |
| `feedback_entries` | FeedbackEntry | main.dart | 1 screen | catat/transaction_processor |

---

### 4. Repository/Service Map

| Service | Location | Responsibility |
|---------|----------|---------------|
| `ApiService` | services/api_service.dart | HTTP client for all backend calls |
| `TransactionProcessingService` | services/transaction_processing_service.dart | AI voice processing + `updateAccountBalances()` |
| `SaldoAmanService` | services/saldo_aman_service.dart | Saldo aman calculations |
| `DummyDataService` | services/dummy_data_service.dart | Generate dummy data to Hive |
| `LevelService` | services/level_service.dart | User level/XP system |
| `PersonaService` | services/persona_service.dart | Persona management |
| `PersonaInferenceService` | services/persona_inference_service.dart | Infer persona from transactions |
| `SmartNotificationService` | services/smart_notification_service.dart | Notification scheduling |
| `BackupService` | services/backup_service.dart | Backup/restore |
| `TemplatePredictionService` | services/template_prediction_service.dart | Transaction templates |

**NO dedicated TransactionRepository or AccountRepository exist.** CRUD is done directly on Hive boxes from screens.

---

### 5. State Refresh Matrix

| Screen | Mechanism | Reactive? | Notes |
|--------|-----------|-----------|-------|
| DashboardScreen | 6x ValueListenableBuilder | ✅ YES | accounts, transactions, budgets, goals, debt_loans, wishlists |
| StatisticsScreen | 3x ValueListenableBuilder | ✅ YES | transactions, categories, budgets |
| WalletScreen | 2x ValueListenableBuilder | ✅ YES | accounts, transactions |
| BudgetScreen | 2x ValueListenableBuilder | ✅ YES | budgets, transactions |
| TransactionListScreen | 1x ValueListenableBuilder | ✅ YES | transactions |
| SaldoAmanScreen | initState + setState | ❌ NO | Loads once, no auto-refresh |
| CategoryListScreen | initState + setState | ❌ NO | Loads once, no auto-refresh |
| AccountListScreen | initState + setState | ❌ NO | Loads once, no auto-refresh |
| FinancialGoalsScreen | VLB + initState + setState | ⚠️ PARTIAL | VLB for box changes, initState for initial load |
| WishlistScreen | VLB + initState + setState | ⚠️ PARTIAL | Same pattern |

---

### 6. CRUD Matrix

#### Transaction

| Operation | Implementation | Path | Issues |
|-----------|---------------|------|--------|
| CREATE | `_onSubmit()` in transaction_screen.dart | box.add() + _applyAccountBalance() | Also duplicated in transaction_list_screen.dart line 140 |
| READ | ValueListenableBuilder in dashboard/stats/wallet | Reactive via box.listenable() | ✅ OK |
| UPDATE | `_onSubmit()` with widget.transaction != null | box.put() + reverse old + apply new | Uses _findAccountKey loop |
| DELETE | Not found in transaction_screen | — | ❌ MISSING |

#### Account

| Operation | Implementation | Path | Issues |
|-----------|---------------|------|--------|
| CREATE | add_edit_account_screen | account_box.put() | Via account_list_screen |
| READ | VLB in dashboard/wallet | Reactive | ✅ OK |
| UPDATE | add_edit_account_screen | account_box.put() | Via account_list_screen |
| DELETE | account_list_screen | account_box.delete() | Needs policy for accounts with transactions |

#### Category

| Operation | Implementation | Path | Issues |
|-----------|---------------|------|--------|
| CREATE | add_edit_category_screen | Hive box + API | Hive fallback added |
| READ | initState in category_list_screen | ❌ NOT REACTIVE | Won't auto-refresh |
| UPDATE | add_edit_category_screen | Hive + API | Works |
| DELETE | category_list_screen | Hive + API | Needs safe delete policy |

---

### 7. Backend/API Map

**47 API endpoints defined in ApiService.**

Key endpoints:
- Auth: `/api/auth/login`, `/api/auth/register`
- Transactions: CRUD + bulk-delete + tags
- Categories: CRUD
- Accounts: CRUD + changes
- Budgets: CRUD
- Goals: CRUD + records
- Wishlist: CRUD + bought
- Tagihan: CRUD
- Tags: CRUD + stats
- Books: CRUD + summary
- Debt/Loans: CRUD
- Backup: upload/download/list
- Export: CSV
- Insight: daily/refresh
- Persona: GET/PUT
- Dashboard: summary
- Health: /health

**Architecture Decision Needed:** Local-only or local-first with sync?

---

### 8. Critical Source Issues Found

| # | Issue | Severity | File | Line |
|---|-------|----------|------|------|
| 1 | **DUPLICATE SAVE** — transaction_list_screen also calls box.add() when TransactionScreen returns | CRITICAL | transaction_list_screen.dart | 140 |
| 2 | **THREE balance update paths** — _applyAccountBalance in transaction_screen, TransactionProcessingService.updateAccountBalances, and transaction_list_screen calls both | CRITICAL | multiple | — |
| 3 | **SaldoAmanScreen not reactive** — uses initState, won't refresh on data change | HIGH | saldo_aman_screen.dart | — |
| 4 | **CategoryListScreen not reactive** — uses initState, won't refresh after add/edit/delete | HIGH | category_list_screen.dart | — |
| 5 | **AccountListScreen not reactive** — uses initState | HIGH | account_list_screen.dart | — |
| 6 | **No TransactionRepository** — direct box access from screens | MEDIUM | architecture | — |
| 7 | **534 untracked files** — nothing committed to git | HIGH | .git | — |
| 8 | **No delete handler** for transactions in TransactionScreen | HIGH | transaction_screen.dart | — |
| 9 | **`_parsedAmount()` uses replaceAll('.','')** — may fail with formatted input | MEDIUM | transaction_screen.dart | 133 |
| 10 | **debugPrint logs still in production code** | LOW | transaction_screen.dart | — |

---

## BATCH PLAN

### Batch A — Transaction & Saldo (CRITICAL)

**Scope:**
- Single canonical submit handler in TransactionScreen
- Remove duplicate save in transaction_list_screen
- Single balance update path (remove _applyAccountBalance, use TransactionProcessingService)
- Calculator confirm ≠ save transaction
- Create, Edit, Delete for transactions
- Balance: create decreases, edit reverse+apply, delete restores
- All reactive screens auto-update

**Files to modify:**
- `lib/screens/transaction_screen.dart` — remove _applyAccountBalance, _reverseAccountBalance, _findAccountKey; clean _onSubmit
- `lib/screens/transaction_list_screen.dart` — remove duplicate box.add at line 140
- `lib/services/transaction_processing_service.dart` — make updateAccountBalances the single source
- Possibly: create `lib/repositories/transaction_repository.dart`

**Risks:**
- Breaking existing Hive data
- Double-counting if old callers still save
- Missing rollback on partial failure

**Acceptance Criteria:**
- Create pengeluaran Rp12.345 from Rp1.000.000 → 1 tx, saldo Rp987.655
- Edit to Rp20.000 → still 1 tx, saldo Rp980.000
- Delete → 0 tx, saldo Rp1.000.000
- Create pemasukan Rp100.000 → saldo +Rp100.000
- Failed balance update → transaction rolled back

**Rollback:** Git checkpoint before batch. Revert all files if unit tests fail.

---

### Batch B — Category (HIGH)

**Scope:**
- CRUD complete with ID-based references
- Type filter in picker
- Safe delete policy
- Stats drill-down (stretch goal)

**Files:** category_list_screen.dart, add_edit_category_screen.dart, transaction_screen.dart (picker), statistics_screen.dart

---

### Batch C — Account & Budget (HIGH)

**Scope:**
- Account CRUD with delete policy
- Budget CRUD with progress calculation
- Net Worth reactive

**Files:** account_list_screen.dart, add_edit_account_screen.dart, budget_screen.dart, add_edit_budget_screen.dart

---

### Batch D — Secondary Features (MEDIUM)

Saving Goals → Wishlist → Tagihan → Debt/Loan → Book → Tag → Persona/Settings

---

### Batch E — Backup/Restore/Export (MEDIUM)

---

### Batch F — Dummy Data Generator (MEDIUM)

7 days, 4-10 tx/day, anti-stacking, marker-based cleanup

---

### Batch G — Backend Decision (HIGH)

Local-only vs local-first+sync. Must be decided before further API work.

---

### Batch H — Icon & Visual (LOW)

After core data stable. Material Icons audit, coffee icon mapping.
