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
- **Phase 3 — Core Transactions:** dashboard, transactions, add/edit,
  categories, payment methods.
- **Phase 4 — Financial Insights:** statistics, reports, budgets.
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
