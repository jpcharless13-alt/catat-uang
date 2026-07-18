# ARCHITECTURE & DATA FLOW — CATAT UANG

**Phase 1 Discovery**  
**Status:** PLANNING

---

## Current Architecture

```
┌─────────────────────────────────────────────────┐
│                    UI Layer                       │
│  DashboardScreen ← 6x VLB (reactive)             │
│  StatisticsScreen ← 3x VLB (reactive)            │
│  WalletScreen ← 2x VLB (reactive)                │
│  BudgetScreen ← 2x VLB (reactive)                │
│  TransactionListScreen ← 1x VLB (reactive)       │
│  TransactionScreen → direct box.add/put           │
│  CategoryListScreen → initState (NOT reactive)    │
│  AccountListScreen → initState (NOT reactive)     │
│  SaldoAmanScreen → initState (NOT reactive)       │
└────────────────────┬────────────────────────────┘
                     │
                     │ Direct Hive box access
                     │ (NO repository layer)
                     │
┌────────────────────▼────────────────────────────┐
│              Services Layer                       │
│  ApiService (HTTP client)                         │
│  TransactionProcessingService (AI + balance)      │
│  DummyDataService (seed data)                     │
│  BackupService (export/import)                    │
│  SaldoAmanService (calculations)                  │
│  LevelService, PersonaService, etc.               │
└────────────────────┬────────────────────────────┘
                     │
                     │ Direct box access
                     │
┌────────────────────▼────────────────────────────┐
│              Hive Boxes (Source of Truth)          │
│  transactions (Transaction, typeId=0)             │
│  accounts (Account, typeId=3)                     │
│  categories (Category, typeId=7)                  │
│  budgets (Budget, typeId=1)                       │
│  goals (FinancialGoal, typeId=2)                  │
│  debt_loans (DebtLoan, typeId=6)                  │
│  wishlists (Wishlist, typeId=18)                  │
│  goal_records (GoalRecord, typeId=19)             │
│  recurring_transactions (typeId=4)                │
│  saldo_aman (SaldoAmanConfig, typeId=8)           │
│  account_books (AccountBook, typeId=16)           │
│  feedback_entries (FeedbackEntry)                 │
└────────────────────┬────────────────────────────┘
                     │
                     │ API calls (best-effort)
                     │
┌────────────────────▼────────────────────────────┐
│              Backend (VPS 51.79.145.27)           │
│  Node.js + Express + PostgreSQL                   │
│  47 API endpoints                                 │
│  JWT auth (userId field)                          │
│  Auth middleware fixed (req.user.id mapping)       │
└─────────────────────────────────────────────────┘
```

---

## Transaction Save Flow (Current — PROBLEMATIC)

```
TransactionScreen._onSubmit()
├── Parse amount from calculator
├── Create Transaction object
├── box.add(transaction) ← SAVE #1 in TransactionScreen
├── _applyAccountBalance(transaction) ← BALANCE UPDATE #1
│   └── _findAccountKey() → accountBox.put(key, updated)
└── Navigator.pop(transaction) ← returns to caller

Caller (transaction_list_screen._navigateToAdd):
├── if result != null:
│   ├── box.add(result) ← SAVE #2 DUPLICATE!
│   ├── TransactionProcessingService.updateAccountBalances(result) ← BALANCE #2 DUPLICATE!
│   ├── TransactionProcessingService.updateFinancialGoalProgress(result)
│   ├── TransactionProcessingService.updateDebtLoanPaymentStatus(result)
│   └── ApiService.createTransaction(...) ← API call
```

**PROBLEMS:**
1. Transaction saved TWICE (TransactionScreen + caller)
2. Balance updated TWICE (_applyAccountBalance + TransactionProcessingService)
3. TransactionListScreen has its own save logic (should not)
4. Dashboard calls TransactionScreen directly (no caller save logic) — different behavior than TransactionListScreen

---

## Recommended Architecture

```
TransactionScreen._onSubmit()
├── Validate
├── Create Transaction object
├── Navigator.pop(transaction) ← ONLY returns data, NO save

Caller (any screen):
├── TransactionRepository.create(transaction)
│   ├── box.add(transaction)
│   ├── AccountRepository.updateBalance(transaction)
│   │   └── accountBox.put(account.id, account.copyWith(...))
│   ├── Verify read-back
│   └── Rollback if balance update fails
├── (optional) ApiService.createTransaction(...) ← async, non-blocking
```

---

## Balance Calculation

**Current:** `Account.saldoSaatIni` is a stored field, mutated via `copyWith()`.

**Formula:**
```
pengeluaran: saldoSaatIni -= nominal
pemasukan:   saldoSaatIni += nominal
edit:        reverse old → apply new
delete:      reverse old
```

**Issue:** `saldoSaatIni` is `final` — must use `copyWith()` to create new object. Previous attempts to mutate directly (`acc.saldoSaatIni -= amount`) silently failed.

---

## Data Flow: Dashboard

```
DashboardScreen
├── VLB(accounts) → totalSaldo = sum of all saldoSaatIni
├── VLB(transactions) → income, expense, recent transactions
├── VLB(budgets) → budget progress
├── VLB(goals) → saving goals
├── VLB(debt_loans) → utang/piutang
└── VLB(wishlists) → wishlist
```

Dashboard IS reactive — will auto-update when any box changes.

## Data Flow: Stats

```
StatisticsScreen
├── VLB(transactions) → grouped by category, period
├── VLB(categories) → category names/icons
└── VLB(budgets) → budget comparison
```

Stats IS reactive.

## Data Flow: Category List

```
CategoryListScreen
├── initState → loadCategories()
│   ├── API getCategories()
│   └── Fallback: Hive box.values
└── setState → rebuild list
```

Category list is NOT reactive — won't auto-refresh when categories change from another screen.

---

## API vs Hive Decision Matrix

| Data | Hive | API | Current Behavior |
|------|------|-----|-----------------|
| Transactions | ✅ Primary | ✅ Best-effort | Save to Hive, fire API async |
| Categories | ✅ Primary | ✅ Best-effort | Hive fallback added |
| Accounts | ✅ Primary | ✅ Best-effort | Both |
| Budgets | ✅ Primary | ✅ Best-effort | Both |
| Goals | ✅ Primary | ✅ Best-effort | Both |
| Auth | ❌ | ✅ Primary | JWT from API |
| Backup | ❌ | ✅ Primary | API only |
| Insight | ❌ | ✅ Primary | API only |

**Decision needed:** Confirm local-only (disable API data calls) OR keep current hybrid (API best-effort with Hive fallback).
