# Personal Expense Tracker

A personal finance app (Flutter, offline-first) that gives the user full
control over their money and their financial periods — including manually
starting a new financial period on any date, without being tied to the
calendar month.

- **Platforms:** Android & iOS
- **Storage:** Local only (Drift + SQLite). No backend, no account, no
  external APIs for core features.
- **Money:** stored as integers in minor units (piasters/cents).
- **Defaults:** Arabic, EGP, system theme (all changeable in Settings).

## Architecture

Feature-first Clean Architecture:

```
lib/
  core/       # theme, constants, utils, errors, DI
  data/       # Drift database, repository implementations
  domain/     # entities, repository contracts
  features/   # shell, home, transactions, statistics, budgets, settings, ...
  app.dart
  main.dart
```

State: Cubit (`flutter_bloc`). DI: GetIt. Database: Drift + SQLite
(schema v1 — see `lib/data/database/tables.dart`).

Key financial rule: a "reset" only closes a financial period and opens a
new one. It never deletes transactions and never zeroes the real,
accumulated balance. Period net starts at 0; the actual balance carries
over as the new period's opening balance.

## Status

- **Phase 1 — Foundation (done):** project, architecture, dependencies,
  light/dark theme, Arabic/English localization (ARB, RTL/LTR), Drift
  schema for all tables, GetIt DI, bottom-navigation shell, functional
  Settings (currency / language / theme). Other tabs are honest empty
  states until their phases land.
- **Phase 2 — Financial Core (done):** financial periods, manual reset
  (close + open in one DB transaction), opening/closing balances,
  transaction-to-period assignment by date, total vs. period-net
  balance separation. Acceptance scenario passes as an integration
  test (Jan 5 – Feb 11, income 10,000 / expenses 4,000 / net 6,000,
  reset to Feb 12 with net 0 and real balance preserved).
- **Phase 3 — Core Transactions (done):** full dashboard (real total
  balance, active-period income/expenses/net, expenses chart from real
  data with fl_chart, expenses by category, recent transactions),
  transactions list grouped by day with search, filters (type,
  category, payment method, period, date range) and sorting, unified
  add/edit transaction screen (type, amount, category, title,
  description, date, time, payment method, notes; category required,
  zero amounts rejected, new category inline), transaction details
  with edit/delete, categories (10 expense + 6 income defaults, icon
  and color, delete-with-move to another category), payment methods
  (5 defaults, add/edit/enable/disable, linked to transactions),
  central quick-add button in the shell. Budget summary stays hidden
  until budgets exist (Phase 4). `flutter analyze` clean,
  `flutter test` 82/82 passed.
- **Phase 4 — Financial Insights (done):** statistics & reports
  (time series daily/weekly/monthly/yearly of income vs. expenses
  from real data with fl_chart, spending by category pie chart,
  current vs. previous period comparison, top spending categories,
  average daily spending, total savings — 0 with an honest empty
  state while there are no savings goals, which arrive in Phase 5)
  and budgets (overall + per-category budgets tied to a financial
  period, spent/remaining/usage %, near-limit warning at 80% and
  over-budget alert, history of closed periods' budgets, untouched
  by later resets). The dashboard shows the active period's overall
  budget progress when one exists. `flutter analyze` clean,
  `flutter test` 111/111 passed.
- **Phase 5 — Advanced Features (done):** savings goals (create,
  edit, delete; deposit/withdraw recorded in `goal_movements` in the
  same DB transaction that updates the saved amount; progress % and
  remaining amount; a goal's saved money is **not** an expense and
  never changes period totals or the total balance — the savings
  screen explains this difference; statistics now shows the real
  total saved across all goals) and recurring transactions (daily /
  weekly / monthly / yearly rules with optional end date and
  pause/resume; generation is idempotent — `last_generated_date`
  cursor plus the unique index on recurring + due date — so restarting
  the app never duplicates; nothing is generated before its due date;
  monthly/yearly steps clamp to the last day of the month
  (Jan 31 → Feb 28 → Mar 31); a due date with no covering financial
  period is recorded as skipped and never retried; creating a new
  financial period never regenerates old occurrences; a generated
  transaction belongs to the period covering its due date). Both
  features are reachable from Settings (plus a savings summary row on
  the dashboard when at least one goal exists); the bottom navigation
  is unchanged. Notifications are **deferred by decision** — not
  implemented in this phase. `flutter analyze` clean,
  `flutter test` 159/159 passed.
- **Phase 6 — Data Management:** DONE 2026-12-09 — JSON backup/restore
  (schema version 1, strict validation, `backup_invalid` /
  `backup_unsupported_version` / `backup_broken_reference` errors;
  import shows a warning dialog with the file's period/transaction
  counts and only replaces the data inside one database transaction
  after a successful import — the current data is never deleted
  first, and a failed import leaves it untouched; the backup covers
  all 10 tables — periods, transactions, categories, budgets, savings
  goals + movements, recurring transactions, payment methods — plus
  the settings), CSV export of transactions (RFC 4180 quoting,
  Arabic/English headers, resolved category/payment names, UTF-8 BOM
  so Excel opens Arabic correctly) with save/share via
  `file_picker`/`share_plus`, a Data Management section in Settings
  (backup, restore, CSV export, About App, Privacy — no data leaves
  the device, no analytics/tracking, no amounts in logs), and an
  optional biometric app lock (`local_auth`, device PIN fallback when
  the device offers it; the lock is off by default, is enabled only
  after a successful authentication, and asks once per launch).
  `flutter analyze` clean, `flutter test` 184/184 passed.
- **Phase 7 — QA:** tests, performance, Android + iOS builds.

## Run

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # Drift codegen
flutter analyze
flutter test
flutter run
```

## Decisions recorded

- Drift (with limited `build_runner` codegen) instead of sqflite.
- `file_picker` / `share_plus` / `local_auth` / `uuid` are deferred to
  Phase 6 — they are unused before backup/restore.
- Phase 6 adds `file_picker` 13.6.0, `share_plus` 13.3.1,
  `local_auth` 3.0.2 and `path_provider` 2.1.6. Backup files are
  saved with `FilePicker.saveFile` (the user picks the location) and
  shared with `SharePlus.instance.share`; `local_auth` 3.x takes the
  `biometricOnly:` flag directly (no `AuthenticationOptions` type).
  **PIN lock is deferred** — `local_auth`'s device-PIN fallback is
  used when the device offers it; no custom PIN screen is built in
  this phase.
- **Biometric lock behavior:** off by default; enabling it requires
  one successful device authentication; the lock gate then asks once
  per launch (and, if the lock is enabled mid-session, the current
  session is already authenticated, so no prompt appears until the
  next launch). A failed authentication keeps the lock off and shows
  an error instead of silently enabling it. A backup restored from a
  file may carry `biometric_lock: true`; it takes effect on the next
  launch.
- `environment` pins `sdk: ^3.5.0` and `flutter: ^3.50.2` (merged
  2026-12-09 with Ali's manual edit, which had loosened the SDK to
  `^3.5.0` on his Mac; `flutter_bloc` stays at `^9.1.2` as he set it).
  Note: the `flutter: ^3.50.2` constraint means the project needs
  Flutter 3.50.2+ — upgrade Flutter on any machine still on an older
  version (e.g. 3.47) before running `flutter pub get` there.
- Phase 5 bundles IBM Plex Sans Arabic (Regular/Medium/SemiBold/
  Bold) in `assets/fonts/` for the app-wide type. The TTF files are
  binary, so the snapshot-push used for GitHub cannot carry them —
  Ali added them himself (commit `48df6fd53` "fonts", 2026-12-09), so
  they are on GitHub now and a fresh clone builds (same as the
  launcher icons, which he also added).
