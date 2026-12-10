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
  with edit/delete, categories (icon
  and color, delete-with-move to another category), payment methods
  (add/edit/enable/disable, linked to transactions),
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
- **Phase 7 — QA:** DONE 2026-12-09 — test-coverage review against §18
  (new tests: file-DB persistence across close/reopen, dashboard
  widget test, periods widget test for history / reset / empty state),
  full UI polish pass on the Phase 1–4 screens in the approved visual
  language (ink/paper/pine/brass/coral/mist, IBM Plex Sans Arabic,
  hero balance, hairlines instead of identical cards), overflow fixes
  found by 360×640 widget tests (label `Expanded` in amount rows,
  day-header ellipsis, budget rows), FAB-overlap fixes (the quick-add
  button is hidden until a first period exists, and every scrollable
  form/list now clears the FAB with 96px bottom padding), stale
  template `MainActivity.kt` under `com/example` deleted from GitHub
  (commit e7892f6), Android release build attempted on this VM (see
  Definition of Done below), iOS build steps documented for Ali's Mac.
  `flutter analyze` clean, `flutter test` 191/191 passed.

- **Post-launch polish (done 2026-12-09):** after Ali's first run of
  the app, four changes, no financial logic touched.
  1. **Palettes redesigned (light + dark).** The first palette was
     too washed-out in light mode and too close to pure black with
     neon-bright accents in dark mode. The ledger identity
     (ink/paper/pine/brass/coral/mist) is kept, with corrected
     values — light: ink `#14211A`, paper `#F7F6F0`, white surfaces
     `#FFFFFF`, pine `#0E5A40` (≈7:1 on paper), brass `#966E1F`
     (large balance figure only, ≈3.8:1 on paper), coral `#A94A26`,
     hairlines `#DCE0D6`, muted text `#5A6A60`; dark: warm
     green-charcoal ground `#101B15`, surfaces `#17251D`, text
     `#E8EEE9`, pine `#63B184`, brass `#D2AC59`, coral `#DE7A52`,
     hairlines `#2B3D32` — no pure black, no neon. One hardcoded
     light color (`AppTheme.paper` as an icon color in the savings
     goal dialog) now uses the theme's `onPrimary`. The full token
     list lives in `lib/core/theme/app_theme.dart`.
  2. **No more test/seed data — the app starts empty.** All seeding
     is deleted: the 16 default categories, the 5 default payment
     methods, `ensureDefaults()` and its three call sites, and the
     "will appear here once they are seeded" copy. The app starts
     with zero categories and zero payment methods. From-zero flows
     still work: the transaction form creates a category inline
     (as before) and now also creates a payment method inline; the
     Categories and Payment Methods screens have designed empty
     states with create buttons. Deleting a category whose
     transactions have no replacement is blocked with a dialog
     that explains the situation and offers to create a replacement
     first — there is no seeded "Other" to fall back to any more
     (the repository still moves transactions to a chosen
     replacement of the same type, in one DB transaction).
  3. **Home redesigned.** First run shows a designed welcome (one
     line explaining the idea: manual financial periods, track your
     spending) with a large button to start the first period. A
     period with no transactions shows a designed zero state — the
     opening balance is visible in the period summary and the block
     invites the first transaction — instead of an empty chart and
     list. The normal dashboard keeps the balance as the single
     bold element, sections separated by hairlines, and now shows
     the period's opening balance in its summary.
  4. **"Clear all data" in Settings → Data management** (danger
     zone, error-colored). Two steps: tapping it opens a dialog
     that lists exactly what is deleted — periods, transactions,
     categories, budgets, savings goals and their movements,
     recurring transactions, payment methods — and that the
     settings (currency, language, theme) stay as they are; only
     the danger button inside the dialog wipes. The wipe deletes
     all nine data tables in one DB transaction, then every cubit
     reloads and the app returns to the home tab's first-run
     welcome. `flutter analyze` clean, `flutter test` 203/203
     passed (was 191/191 before this polish).

- **Period deletion & rename (done 2026-12-10):** Ali asked to
  control periods, not just reset them. Financial History now has
  a per-period menu (⋮) with **Rename** and **Delete**.
  - **Delete rule — only an empty period can be deleted.** A period
    with any transaction is refused: the dialog explains that the
    period has N transactions and that transactions are never
    deleted with a period (delete the transactions first or keep
    the period). The repository enforces this inside one DB
    transaction, so a refused delete changes nothing.
  - **Budgets cascade.** Deleting an empty period also deletes its
    budgets (database FK cascade) — they are meaningless without
    the period — and the confirmation dialog says so.
  - **Deleting the active period is allowed when it is empty**,
    and leaves the app with no active period: Home returns to the
    first-run welcome, the quick-add button hides, and the other
    screens reload so no screen keeps showing the deleted period
    (Budgets/Statistics/Transactions drop a selected period or
    filter that no longer exists).
  - **The total balance stays consistent:** the next period's stored
    opening balance still carries the money forward, so deleting an
    empty period only drops its own opening when it was the only
    period left (covered by a repository test).
  - **Rename changes the name only** — dates, balances and status
    are never edited, because they are derived from the period's
    transactions and the reset chain. Empty names are rejected;
    names are capped at 120 characters.
  - Covered by 16 new tests (repository, cubit, widget — including
    the blocked delete, the budget cascade and the return to the
    welcome screen). `flutter analyze` clean, `flutter test`
    219/219 passed (was 203/203 before this change).

- **UI/UX redesign — Soft Minimal (done 2026-12-10):** full
  UI-only redesign per `REDESIGN_PLAN.md` (approved by Ali with
  decisions D1–D7 as proposed, plus mandatory D8). No financial
  logic, schema, repository, navigation, or calculation was
  touched.
  - **New design system (Phase 2).** Blue brand palette replaces
    the green ledger palette, centralized in `AppTheme`: light
    Primary `#315F7D`, Primary Soft `#E7EFF4`, Background `#F7F5F0`,
    Surface `#FFFFFF`, Secondary Surface `#F0F1EE`, Primary Text
    `#202B35`, Secondary Text `#78838B`, Border `#E5E7E5`, Income
    `#34866B`, Expense `#D66C67`, Warning `#C18B43`; dark Primary
    `#78B5D8`, Primary Soft `#263D4D`, Background `#101A24`, Surface
    `#1B2935`, Secondary Surface `#243441`, Primary Text `#EDF2F5`,
    Secondary Text `#A4B1BB`, Border `#30404D`, Income `#65BD98`,
    Expense `#E7837D`, Warning `#E0B36B`. Green is used only for
    income/positive values, coral/red only for expenses/negative,
    amber only for near-limit. Dedicated income token
    (`AppTheme.income`/`incomeDark`, `AppTheme.incomeOf(context)`)
    because primary is now blue. Component themes added:
    inputs radius 16, dialogs radius 20, NavigationBar indicator
    Primary Soft, chips/segmented selected Primary Soft, buttons
    radius 16, SnackBar theme. Soft shadow in light mode only;
    dark flat. IBM Plex Sans Arabic kept, tabular figures for
    money. Category picker retuned to a muted harmonized set (D1);
    stored category colors are unchanged.
  - **Home Dashboard (Phase 3).** In-body header (app name +
    time-based greeting + "ملخص أموالك") replaces the plain AppBar
    (D4); Actual Balance hero on a Primary Soft surface, labelled
    "الرصيد الفعلي" (D5), blue treatment; compact income/expense
    row; period card (name, dates or "open-ended", status chip,
    income/expense/net, transaction count) with no progress
    indicator for open-ended periods (D7); restyled charts, top
    categories, recent transactions; extended FAB kept (D6).
    New l10n keys: `actualBalance`, `homeSummaryTitle`,
    `homeGreetingMorning`, `homeGreetingEvening` (generated with
    Flutter 3.50.2; the `material_ui` Arabic delegates block
    survives regeneration — see the delegates note below).
    Period actions use a `Wrap` so the two buttons stack instead
    of clipping at 360px.
  - **Remaining screens (Phase 4).** Same language on
    Transactions (unified filter row), Add/Edit (shared
    `TypeToggle`: selected side tinted Income/Expense — a
    SegmentedButton cannot tint its two sides differently),
    Categories, Statistics (overflow-safe summary row), Budgets,
    Savings Goals, Recurring, Periods, Payment Methods, Settings,
    Data Management, Start/Reset Period, Transaction Details, all
    dialogs (radius 20) and error SnackBars (shared
    `showErrorSnackBar`, Expense token). 31 inline
    `OutlineInputBorder`s removed so the themed radius applies.
  - **D8 — English digits everywhere.** Centralized in
    `lib/core/utils/digits.dart`: `Digits.normalize` converts
    Arabic-Indic (٠-٩) and Persian (۰-۹) digits to 0-9;
    `DigitNormalizingFormatter` normalizes numeric input while
    typing and on paste, preserving the cursor; `Money.format`
    normalizes its output and `Money.tryParseMajorToMinor`
    normalizes its input; every displayed date goes through
    `AppDates.format`, which normalizes digits while keeping
    Arabic month names and RTL layout. All 7 numeric fields use
    the formatter. No values, calculations, or stored data
    changed. The only un-normalized time display is the
    framework's own time-picker dialog (`MaterialLocalizations`).
    Acceptance tests in `test/core/utils/digits_test.dart`
    (typing `١٢٣٤` → `1234`, pasting `۱۲۳۴` → `1234`, Arabic UI
    with English digits).
  - Verified D1–D8 one by one (see plan §7 + this section);
    `flutter analyze` clean, `flutter test` 235/235 passed (was
    219/219 before the redesign; +13 D8 tests, +2 home tests, +1
    statistics overflow test).

## Definition of Done

The 15 items of §21, checked one by one against the real app
(2026-12-09, Phase 7):

- [x] **Every screen works and is wired to the DB** — Dashboard,
  Transactions, Add/Edit, Transaction Details, Categories, Payment
  Methods, Statistics, Budgets, Savings Goals, Recurring, Periods
  (History / Reset / Start First Period), Settings, Data Management.
  No dead screens; empty states are honest, not fake data.
- [x] **Money calculations are correct** — amounts are integers in
  minor units everywhere; period income/expenses/net, opening =
  previous closing, total balance vs. period net are separated and
  covered by repository + acceptance tests.
- [x] **Data persists across a restart** — proven by
  `test/data/persistence_test.dart`: a file-backed DB is closed and
  reopened, and periods, transactions, the active period and the
  balances all come back intact.
- [x] **No decorative buttons** — every button is wired; the quick-add
  FAB is hidden until a first period exists (adding a transaction
  without a period is impossible), and all empty states offer a real
  action.
- [x] **No analyzer errors** — `flutter analyze` clean
  (2026-12-09, Phase 7).
- [x] **Backup / Restore work for real** — JSON schema v1 export and
  import with strict validation, import inside one DB transaction,
  failed import leaves data untouched (Phase 6 tests).
- [x] **Arabic / English + RTL / LTR** — ARB localization for both
  languages; the whole UI is built direction-aware.
- [x] **Full manual control of each period's start** — the user picks
  the start date (and name/opening balance/notes) of the first period
  and of every reset; no automatic period is ever created.
- [x] **Reset never deletes and never zeroes the balance** — reset
  closes the active period and opens the next in one DB transaction;
  transactions stay in their original period and the real accumulated
  balance is preserved (acceptance test).
- [x] **Any previous period can be revisited** — Financial History
  lists every period with its summary; a transaction dated in a
  closed period stays in that period.
- [x] **Tests per §18** — 191 tests: domain rules, repositories,
  widget tests (dashboard, transactions, periods, recurring, savings,
  backup UI) and the full acceptance scenario as an integration test.
  `flutter test` 191/191 passed.
- [x] **No overflow at phone sizes, Safe Areas respected** — widget
  tests pump the dashboard and the transactions tab at 360×640 and
  scroll through them asserting no `FlutterError`; the overflow they
  caught (amount rows, day header, budget rows) is fixed, and every
  scrollable clears the central FAB.
- [x] **Performance** — screens read through their Cubits with scoped
  `BlocBuilder`s; no global rebuilds, no `setState` in feature pages
  (only the date pickers' local state). No new performance work was
  needed beyond the existing architecture.
- [ ] **Android release APK builds** — **could NOT be built on this
  VM (documented failure, not a claim of success).** The Android SDK
  was installed manually (platform-tools, platforms android-34,
  build-tools 34.0.0, licenses accepted) and Gradle 9.5.0 was
  installed, but every `flutter build apk --release` fails the same
  way: `Could not dispatch a message to the daemon` —
  `java.io.IOException: Connection reset by peer` writing to the
  Gradle daemon on 127.0.0.1. Root cause, proven with a two-process
  Java probe: cross-process TCP on this VM is intercepted by the
  sandbox (`muse: Other TCP connections is turned off for this
  assistant... switch other_tcp from Deny to Ask` in Muse settings →
  Permissions → Direct network protocols) — the daemon never receives
  the connection at all. Gradle's client↔daemon IPC is plain TCP
  between two JVM processes, so no Gradle Android build can run here
  until that permission is allowed. **Build it on Ali's Mac instead:**
  `flutter upgrade` (3.47.7+), `flutter pub get`, then
  `flutter build apk --release` — the APK lands in
  `build/app/outputs/flutter-apk/app-release.apk`.
- [ ] **iOS release build** — impossible on Linux; needs Ali's Mac
  (Flutter 3.47.7+, `flutter pub get`, then `flutter build ios
  --release` from Xcode). Steps are in the Phase 7 report.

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
- `environment` pins `sdk: ^3.5.0` and `flutter: >=3.47.7 <4.0.0` (merged
  2026-12-09 with Ali's manual edit, which had loosened the SDK to
  `^3.5.0` on his Mac; `flutter_bloc` stays at `^9.1.2` as he set it).
  Note: the `flutter: >=3.47.7 <4.0.0` constraint means the project
  supports Flutter 3.47.7+ through the 3.x release line.
- **Generated localizations:** `lib/l10n/app_localizations.dart` is
  produced by `flutter gen-l10n`. Ali's regen on Flutter 3.47.7
  (commit `e87619b`) switched its delegates to stock
  `flutter_localizations` — but those delegates do **not** support
  Arabic, so `AppBar` finds no `MaterialLocalizations` in the `ar`
  locale and the data-management tests fail. The `material_ui`
  delegates are kept deliberately: `material_ui` is the fork that
  adds Arabic support, and `gen-l10n` on Flutter 3.50.2 generates
  them. If Ali regens on 3.47.7 again, re-apply the `material_ui`
  delegates block afterwards.
- **No seeding (decided 2026-12-09, post-launch polish):** the app
  ships with zero categories and zero payment methods; the user
  creates what they need. `isDefault` on `Category` is a legacy
  flag kept only for old backups — no code creates default
  categories any more. Deleting a used category always needs a
  same-type replacement chosen by the user; nothing is created
  implicitly.
- **Palette revision (2026-12-09):** see the post-launch polish
  section above for the light/dark hex values; the original
  `#12261F/#F5F4EE/#14634A/#C19A3D/#C4552D` values were retired
  for low contrast (light) and near-black/neon (dark).
- Phase 5 bundles IBM Plex Sans Arabic (Regular/Medium/SemiBold/
  Bold) in `assets/fonts/` for the app-wide type. The TTF files are
  binary, so the snapshot-push used for GitHub cannot carry them —
  Ali added them himself (commit `48df6fd53` "fonts", 2026-12-09), so
  they are on GitHub now and a fresh clone builds (same as the
  launcher icons, which he also added).
