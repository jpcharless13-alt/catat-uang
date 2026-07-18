# STATE REFRESH MATRIX — CATAT UANG

**Phase 1 Discovery**

---

## Screen-by-Screen State Mechanism

| Screen | Mechanism | Reactive? | Boxes Listened | Refresh Trigger |
|--------|-----------|-----------|----------------|-----------------|
| DashboardScreen | 6x ValueListenableBuilder | ✅ YES | accounts, transactions, budgets, goals, debt_loans, wishlists | Any box change |
| StatisticsScreen | 3x ValueListenableBuilder | ✅ YES | transactions, categories, budgets | Any box change |
| WalletScreen | 2x ValueListenableBuilder | ✅ YES | accounts, transactions | Any box change |
| BudgetScreen | 2x ValueListenableBuilder | ✅ YES | budgets, transactions | Any box change |
| TransactionListScreen | 1x ValueListenableBuilder | ✅ YES | transactions | Transaction box change |
| FinancialGoalsScreen | VLB + initState + setState | ⚠️ PARTIAL | goals (VLB), goal_records (initState) | Goals box change only |
| WishlistScreen | VLB + initState + setState | ⚠️ PARTIAL | wishlists (VLB) | Wishlist box change only |
| SaldoAmanScreen | initState + setState | ❌ NO | saldo_aman, accounts (manual load) | Manual only |
| CategoryListScreen | initState + setState | ❌ NO | categories (manual load) | Manual only |
| AccountListScreen | initState + setState | ❌ NO | accounts (manual load) | Manual only |
| BookListScreen | initState + setState | ❌ NO | account_books (manual load) | Manual only |
| DebtDetailScreen | initState + setState | ❌ NO | debt_loans (manual load) | Manual only |
| DebtReportScreen | initState + setState | ❌ NO | debt_loans, transactions (manual) | Manual only |
| ExportScreen | initState + setState | ❌ NO | transactions (manual load) | Manual only |
| CalendarScreen | VLB | ✅ YES | transactions | Transaction box change |
| BudgetDetailScreen | initState + setState | ❌ NO | budgets (manual load) | Manual only |

---

## Problem Summary

### Reactive (auto-refresh): 6 screens
- DashboardScreen ✅
- StatisticsScreen ✅
- WalletScreen ✅
- BudgetScreen ✅
- TransactionListScreen ✅
- CalendarScreen ✅

### Partially Reactive: 2 screens
- FinancialGoalsScreen ⚠️
- WishlistScreen ⚠️

### NOT Reactive (manual load only): 8 screens
- SaldoAmanScreen ❌
- CategoryListScreen ❌
- AccountListScreen ❌
- BookListScreen ❌
- DebtDetailScreen ❌
- DebtReportScreen ❌
- ExportScreen ❌
- BudgetDetailScreen ❌

---

## Impact

When a transaction is created:
- ✅ Dashboard auto-updates (saldo, income, expense, recent tx)
- ✅ Stats auto-updates (category breakdown)
- ✅ Wallet auto-updates (account balance)
- ✅ Budget auto-updates (progress)
- ✅ Transaction list auto-updates
- ❌ Saldo Aman does NOT auto-update
- ❌ Category list does NOT auto-refresh after category CRUD
- ❌ Account list does NOT auto-refresh after account CRUD

---

## Fix Priority

| Screen | Priority | Fix |
|--------|----------|-----|
| CategoryListScreen | HIGH | Add ValueListenableBuilder for categories box |
| AccountListScreen | HIGH | Add ValueListenableBuilder for accounts box |
| SaldoAmanScreen | MEDIUM | Add ValueListenableBuilder for accounts + saldo_aman |
| BookListScreen | LOW | Add VLB or refresh on pop |
| DebtDetailScreen | LOW | Add VLB or refresh on pop |
