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
- **Phase 5 — Advanced:** savings goals, recurring transactions.
- **Phase 6 — Data Management:** backup/restore (JSON), CSV export.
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
- `environment` pins `sdk: ^3.5.0` and `flutter: ^3.50.2` (merged
  2026-12-09 with Ali's manual edit, which had loosened the SDK to
  `^3.5.0` on his Mac; `flutter_bloc` stays at `^9.1.2` as he set it).
  Note: the `flutter: ^3.50.2` constraint means the project needs
  Flutter 3.50.2+ — upgrade Flutter on any machine still on an older
  version (e.g. 3.47) before running `flutter pub get` there.
