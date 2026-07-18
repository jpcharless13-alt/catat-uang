# ICON MAP — CATAT UANG

**Batch H Audit**

---

## Coffee Icons (42 used / 57 total)

### Used in code (42)

| Folder | Icons | Used In |
|--------|-------|---------|
| `icons/kategori/` | 10 (all) | transaction_screen picker, category_list, budget |
| `icons/akun/` | 7 (all) | account_list, wallet, transaction picker |
| `icons/fitur/` | 8 (all) | dashboard quick actions, backup, export |
| `icons/persona/` | 3 (all) | persona_selector, dashboard |
| `icons/status/` | 3 (all) | saldo_aman screen |
| `icons/navigasi/` | 5 (all) | bottom nav active state |
| `icons/bottom-nav/` | 4 inactive | bottom nav inactive state |
| `grafik/` | 2 (empty-state, error-state) | empty/error placeholders |

### Unused (15) — safe to keep as future assets

| File | Reason Unused |
|------|---------------|
| `bottom-nav/nav-*-active.png` (4) | Active state uses `navigasi/` folder instead |
| `grafik/badge-*.png` (3) | Level system badges — future feature |
| `grafik/onboarding-*.png` (3) | Onboarding illustrations — future feature |
| `grafik/loading-state.png` | Loading placeholder — future |
| `grafik/splash-screen.png` | Splash screen — future |
| `grafik/app-background.png` | Background — future |
| `grafik/share-card.png` | Share card — future |
| `fitur/nav-home.png` | Duplicate of `navigasi/nav-home.png` |

---

## Material Icons (222 unique, 566 uses)

### System Controls (KEEP as Material Icons)
- Back: `Icons.arrow_back_rounded`
- Close: `Icons.close`
- Edit: `Icons.edit`
- Delete: `Icons.delete_outline`
- Chevron: `Icons.chevron_right_rounded`
- Add: `Icons.add`
- Save: `Icons.save`
- Check: `Icons.check_circle`
- Search: `Icons.search`
- Visibility: `Icons.visibility`

### Feature Icons (could migrate to coffee, but LOW priority)
- `Icons.account_balance_wallet` → could use coffee akun icons
- `Icons.receipt_long` → could use coffee fitur icons
- `Icons.school`, `Icons.work` → category icons

---

## Recommendation

**Status: STABLE.** All 42 coffee icons are properly wired. Material Icons for system controls is correct per design spec. The 15 unused coffee assets are future-ready assets, not dead code.
