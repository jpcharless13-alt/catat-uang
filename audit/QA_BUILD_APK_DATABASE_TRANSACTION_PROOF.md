# QA BUILD — IDENTITY VALIDATION

**Tanggal:** 18 Juli 2026

---

## IDENTITY VALIDATION

```
CANONICAL PROJECT: D:\edun assistant\catatuang_app
OTHER PROJECT COPIES: D:\edun assistant\catatuang-app (v1, branch main, commit 61eb590)
BRANCH: clean-main
COMMIT: 185ad7d
MODIFIED FILES: transaction_screen.dart, main_scaffold.dart, dashboard_screen.dart, category_list_screen.dart, category_icon_grid.dart, saldo_aman_screen.dart, persona_selector_screen.dart, bottom_nav_with_fab.dart, build.gradle.kts

CONNECTED DEVICES: emulator-5554 (sdk_gphone64_x86_64, Android 14)
CATAT UANG PACKAGES: com.catatuang.catatuang_app, com.catatuang.catatuang_app.qa

ACTIVE PRODUCTION PACKAGE: com.catatuang.catatuang_app
ACTIVE VERSION: 1.0.0
ACTIVE APK PATH: /data/app/.../com.catatuang.catatuang_app-.../base.apk
ACTIVE DATABASE PATH: /data/user/0/com.catatuang.catatuang_app/
ACTIVE HIVE: transactions.hive (4749 bytes, 11:33), accounts.hive (781 bytes, 11:33)

QA PACKAGE: com.catatuang.catatuang_app.qa
QA BUILD MARKER: 1.0.0-qa.1784364368841
QA VERSION: 1.0.0-qa.1784364368841
BUILT APK SHA256: 773458763b40973117f8a2a82f90155c1bc58c58f210916fabf16371b036cbd0
INSTALLED APK SHA256: (need pull to verify)
HASH MATCH: PENDING

SOURCE INTEGRITY:
_onSubmit: 1 (canonical)
_onFabTap: 1 (definition) + 1 (usage)
SAVE HANDLERS: 1 (_onSubmit)
box.add: 2 (create branch + edit-without-key branch)
accountBox.put: 4 (2 apply + 2 reverse)
DUPLICATE CODE: NONE
FLUTTER ANALYZE: TIMEOUT (120s)

QA DATABASE:
QA DATA DIR: /data/user/0/com.catatuang.catatuang_app.qa/
QA HIVE FILES: NONE (clean)
QA TRANSACTION COUNT: 0
QA ACCOUNT COUNT: 0
QA CATEGORY COUNT: 0
QA DATABASE ISOLATED: YES
```

---

## NEXT STEPS

1. Register test user on QA
2. Create seed data (1 account, 1 category)
3. Test transaction create
4. Verify Hive read-back
5. Verify balance update

---

**Dibuat oleh:** Hermes Agent
