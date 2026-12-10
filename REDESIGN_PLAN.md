# UI/UX Redesign Plan — Personal Expense Tracker

**Scope:** UI/UX redesign only. The app is functionally complete; no business logic,
calculations, period behavior, database schema, models, repositories, navigation
routes, or data handling changes. No new features. No mock data.
**Status:** Phase 1 (UI Audit) — plan only. No source file has been modified.
**Baseline verified during audit:** `flutter analyze` clean, `flutter test` 219/219 passing.

---

## 1. Audit summary

### 1.1 Structure & navigation

- Clean Architecture, feature-first: `lib/core` (theme, DI, utils), `lib/data`,
  `lib/domain`, `lib/features/*`, `lib/l10n`. State: Cubit (`flutter_bloc`) +
  GetIt; no business logic in widgets.
- Root: `app.dart` rebuilds on `SettingsCubit` (locale, `ThemeMode`, currency).
  `AppShell` is an `IndexedStack` with a Material 3 `NavigationBar` — 5
  destinations, preserved as-is: Home, Transactions, Statistics, Budgets,
  Settings. Central `FloatingActionButton.extended` (label "إضافة معاملة"),
  `centerFloat`, hidden until the first financial period exists.
- Secondary screens (pushed, not tabs): Categories, Payment Methods, Savings
  Goals (+ details), Recurring (+ add/edit), Periods history, Start First
  Period, Reset Period, Transaction details, Data Management (backup/restore,
  CSV export, clear-all-data), plus dialogs for all forms.
- All screens are real-data backed; empty/loading/error states exist via the
  shared `EmptyState` widget. No dead buttons found.

### 1.2 Current design system

- Single source of truth: `lib/core/theme/app_theme.dart` — named tokens
  (`ink`, `paper`, `pine`, `brass`, `coral`, `mist` + dark variants) mapped
  into light/dark `ColorScheme`s. Light: green-based ledger palette
  (pine `#0E5A40` primary, brass `#966E1F` balance accent, coral `#A94A26`
  expenses, paper `#F7F6F0` background). Dark: warm green-charcoal
  (`#101B15` ground, pine `#63B184`, brass `#D2AC59`).
- Typography: one family, **IBM Plex Sans Arabic** (4 weights in
  `assets/fonts/`, family `IBMPlexSansArabic`), tabular figures for money
  (`AppTheme.tabularFigures`), sentence case, no all-caps. RTL Arabic first,
  English LTR supported via ARB files + `material_ui` fork delegates.
- Shared components: `LedgerSection` (title + hairline divider, no cards),
  `EmptyState` (icon + title + body + action), `TransactionTile` (+ `DayHeader`).
  Layout language: sections separated by hairlines and spacing, not identical
  cards. **No `Card` widget and no `BoxShadow`/`elevation` anywhere in the app.**
- `fl_chart` for charts (home expense bars, statistics income-vs-expense bars
  + category pie). Income = theme primary, expenses = theme error.

### 1.3 Hardcoded colors & inconsistencies found

- **Almost none.** Zero `Color(0xFF…)` literals outside `app_theme.dart`.
  Zero `Colors.*` except one: `Colors.white` for pie-slice `%` labels in
  `statistics_page.dart:220` (must become theme-aware — unreadable on light
  slices in the new palette).
- **User-chosen category colors are data, not design tokens:**
  `CategoryIcons.pickerColors` (12 saturated colors: orange, purple, red,
  teal…) is the color-picker palette for categories, and `Color(category.color)`
  drives transaction tiles, category rows, home by-category bars, and the
  statistics pie. These 12 colors will clash with the calm blue palette —
  see decision D1.
- **Inconsistencies to unify:**
  - AppBars: all `centerTitle: true`, but titles are plain page names;
    Home has no header identity at all (just "الرئيسية").
  - Input borders: forms use default `OutlineInputBorder` (4 px radius) while
    the spec wants 16–22 px — radius is not themed anywhere.
  - Dialogs use default `AlertDialog` radius; danger buttons style
    themselves inline (`data_management_page.dart`); no shared dialog/button
    theme.
  - Budget status color: `nearLimit` currently uses `colorScheme.secondary`
    (brass); in the new system it must map to the new Warning token.
  - Home mixes patterns: balance as a bare brass figure, period as plain
    amount rows, budget as a progress bar, savings as a tappable row, chart
    and category list as ledger sections, reset/history as two full-width
    buttons at the bottom. The hierarchy is correct but the visual weight is
    flat — the balance does not read as the hero.
  - Statistics: three summary figures in one row can overflow on narrow
    screens (360 px); pie legend duplicates the category rows below it.
  - Transactions filter bar: horizontal scroll row mixing `FilterChip`s,
    bare `DropdownButton`s and a `TextButton` — visually noisy, inconsistent
    with the period dropdowns (`DropdownButtonFormField`) used on Statistics
    and Budgets.

### 1.4 Two checks explicitly requested

- **(a) Notification icon: NOT present.** No notification system, icon, or
  badge exists anywhere in the code (`grep notif` → zero hits). The spec's
  "notification icon if already supported" therefore does **not** apply —
  **no notification icon will be added** (that would be a new feature).
- **(b) Balance show/hide: NOT present.** No hide/show balance state, eye
  icon, or setting exists (`grep hideBalance/showBalance/visibility` → zero
  hits). The spec's "if already supported" therefore does **not** apply —
  **no show/hide interaction will be added**.

---

## 2. New design system (Phase 2)

### 2.1 Color tokens — replace the green ledger palette

All colors live in `AppTheme` as named tokens, mapped into the existing
light/dark `ColorScheme`s. No hardcoded colors in widgets (the one
`Colors.white` is removed). Blue is the brand color; green is used **only**
for income / positive values; coral/red **only** for expenses / negative /
over-budget; warning amber only for near-limit states.

| Token | Light | Dark |
|---|---|---|
| Primary (blue) | `#315F7D` | `#78B5D8` |
| Primary Soft | `#E7EFF4` | `#263D4D` |
| Background | `#F7F5F0` | `#101A24` |
| Surface | `#FFFFFF` | `#1B2935` |
| Secondary Surface | `#F0F1EE` | `#243441` |
| Primary Text | `#202B35` | `#EDF2F5` |
| Secondary Text | `#78838B` | `#A4B1BB` |
| Border | `#E5E7E5` | `#30404D` |
| Income (green) | `#34866B` | `#65BD98` |
| Expense (coral/red) | `#D66C67` | `#E7837D` |
| Warning (amber) | `#C18B43` | `#E0B36B` |

Mapping into `ColorScheme`: `primary` = Primary, `primaryContainer` =
Primary Soft, `surface` = Surface, `surfaceContainerHighest` = Secondary
Surface, `onSurface` = Primary Text, `onSurfaceVariant` = Secondary Text,
`outline`/`outlineVariant` = Border, `error` = Expense, `secondary` = Warning
(used only for near-limit status — see §2.3). Income needs a dedicated token
outside `ColorScheme` (e.g. `AppTheme.income` / `incomeDark`) because
`primary` is now blue, not green — **this is the single most important
token change**: every place that currently reads "income = primary" must
switch to the income token, and "expense = error" stays valid.

### 2.2 What changes, what stays

- **Stays:** one font family (IBM Plex Sans Arabic — already a dependency,
  already bundled); tabular figures for money; sentence case; hairlines +
  spacing as the section separator; `LedgerSection` and `EmptyState` as the
  shared building blocks (restyled, not replaced); all Cubits, repositories,
  routes, and validation.
- **Goes away:** brass as the balance accent; pine as primary; green-charcoal
  dark ground (replaced by cool blue-charcoal `#101A24`).
- **New theme additions:** `InputDecorationTheme` (16 px radius, border color
  = Border token), `DialogTheme` (20 px radius), `NavigationBarTheme`
  (indicator = Primary Soft), `SegmentedButtonTheme` / `ChipTheme` (selected
  state = Primary Soft + Primary text), `FilledButton`/`OutlinedButton` radius
  16 px, `SnackBarTheme` (surface, on-surface text). Soft shadow in light
  mode only, used sparingly (balance hero + dialogs); dark mode flat.
- **Radius scale:** 16 px (inputs, chips, small surfaces), 20 px (hero,
  dialogs, period card), 22 px max. No other radii introduced.

### 2.3 Status-color mapping (single source of truth)

| State | Token |
|---|---|
| Income / positive / on-track budget | Income |
| Expense / negative / over-limit | Expense (`error`) |
| Near limit (≥80%) | Warning (`secondary`) |
| Neutral / informational | Primary (blue) / Secondary Text |

---

## 3. Home Dashboard redesign (Phase 3)

Current home (`home_page.dart`, 616 lines) keeps its data flow and Cubits
exactly; only layout and styling change. New hierarchy, top to bottom:

- **A. Header (replaces the plain AppBar title):** in-body header — app name
  ("تتبّع المصاريف" / "Expense Tracker"), a simple greeting, page title
  **"ملخص أموالك"**. No notification icon (not supported — §1.4a). The
  `AppBar` on Home becomes a minimal surface bar or is removed in favor of
  the in-body header (decision D4). New l10n keys required (see §7).
- **B. Actual Balance hero:** the single most prominent element. Primary
  Soft surface (20 px radius, soft shadow in light only), label "الرصيد
  الفعلي", large tabular figure in Primary Text with the currency — **blue
  treatment, not green, not brass**. Clearly separated from the period net
  below; no show/hide control (not supported — §1.4b). Keep the existing
  "الرصيد الإجمالي" copy or relabel to "الرصيد الفعلي" per spec (decision
  D5 — one new/changed l10n string).
- **C. Income & Expenses:** one compact row of two quiet sections (label +
  tabular amount), green for income, coral for expenses — visually subordinate
  to the hero, not competing with it. Replaces the current amount-row list
  for these two figures.
- **D. Current Financial Period card:** the only card-like surface on the
  screen (Secondary Surface, 20 px radius): period name, start date, end
  date or "بدون نهاية محددة", status chip (active/closed), and its own
  income / expense / net rows + transaction count. **No progress bar and no
  progress indicator when the period has no end date** (none exists today;
  none will be added). Actions: "تصفير الدورة" and "الدورات السابقة" become
  one clear row (primary action + quiet text action) instead of two stacked
  full-width buttons.
- **E. Spending Overview:** existing `fl_chart` bar chart, restyled —
  primary-blue bars, no gridlines (already none), bottom labels only, tooltip
  uses theme `onInverseSurface`. Keep the 180 px height.
- **F. Top Expense Categories:** existing rows (icon + name + amount +
  percentage + proportional bar) kept, but the bar color follows the
  category's stored color at reduced emphasis; no colorful cards. If D1
  retunes the picker, new categories harmonize automatically.
- **G. Recent Transactions:** existing `TransactionTile` list, restyled —
  category icon in a Primary-Soft-tinted circle (not the raw category color
  at full strength), title/date/payment, signed amount in Income/Expense
  tokens, hairline separators, no per-row cards. "عرض الكل" trailing action
  kept.
- **H. Quick Add:** keep the existing extended FAB (`centerFloat`, hidden
  until a period exists) — restyle in Primary; do not change the add flow.
  Bottom padding (96 px) already reserves space for it.
- **I. Bottom Navigation:** same 5 destinations, same order; restyle via
  `NavigationBarTheme` (indicator = Primary Soft, selected icon/label =
  Primary). Verify RTL/LTR alignment after the change.
- Existing Home extras are preserved, restyled: budget summary strip (uses
  Warning/Expense status mapping §2.3), savings row (Income token), first-run
  welcome and zero-transaction states (redesigned in the new language, same
  copy and CTAs).

---

## 4. Remaining screens (Phase 4)

Same language, no functional change. Per screen, the visual work is:

| Screen | Visual changes |
|---|---|
| Transactions | Filter bar unified: `FilterChip`s + `DropdownButtonFormField`s in one quiet row; `DayHeader` in Primary; tiles per §3G. Search field gets themed 16 px radius. |
| Add/Edit Transaction | Segmented expense/income control restyled (selected = Income/Expense tint, not blue for both); amount field prominent, tabular, 16 px radius; dropdowns + date/time pickers themed; save button full-width primary. Validation copy unchanged. |
| Categories | Section headers in Primary; rows with muted icon chips; color picker retuned per D1; delete-with-replacement dialog restyled. |
| Statistics & Reports | Period dropdown + granularity `SegmentedButton` themed; summary figures row made overflow-safe (wrap/scale on 360 px); income-vs-expense bars in Income/Expense tokens; pie keeps category colors but `%` labels become theme-aware (fixes the `Colors.white` bug); comparison rows and average-daily/total-savings figures in the new type scale. |
| Budgets | Rows keep hairline separation; progress bars in Income/Warning/Expense by status (§2.3); history section visually quieter (Secondary Text headers). Add/edit dialog restyled. |
| Savings Goals | Goal rows with restrained progress bars (Primary); deposit/withdraw dialog restyled; details page amounts in Income token for saved totals. |
| Recurring Transactions | Rule rows restyled like transaction tiles; frequency chips themed; add/edit form same treatment as Add/Edit Transaction. |
| Periods & History | Period tiles keep the ledger-row pattern; status chip in Primary Soft (active) / Secondary Surface (closed); rename/delete dialogs restyled; delete-blocked dialog unchanged in copy. |
| Payment Methods | Rows with type icons in Primary Soft chips; disabled state uses Secondary Text; form dialog restyled. |
| Settings | Section headers in Primary; `RadioListTile`s and the biometric switch themed; navigation tiles keep chevron pattern. |
| Data Management | Backup/restore/CSV tiles unchanged in structure; danger zone keeps Expense token for the wipe action; dialogs restyled (20 px radius). |
| Start First Period / Reset Period | Summary/impact sections keep the ledger-row pattern (they are already hairline columns misnamed "cards"); confirm buttons primary; impact preview numbers tabular. |
| Transaction Details | Amount hero in Income/Expense token by type; detail rows as ledger rows; edit/delete actions unchanged. |
| All dialogs & SnackBars | 20 px dialog radius, themed buttons, error SnackBars in Expense token. |
| Empty / loading / error states | `EmptyState` restyled (Primary-tinted icon, same copy); loading spinners in Primary. |

---

## 5. Responsive & accessibility (applies to Phases 2–5)

- Target widths 360–430 px first (overflow tests already exist for 360×640
  in `home_widget_test.dart` — extend the pattern to Statistics and
  Transactions filter rows). No fixed heights except chart heights.
- Safe areas respected (existing 96 px bottom padding above the FAB/nav is
  kept and verified per screen).
- Touch targets ≥ 48 px (IconButtons in budget rows and period menus are
  checked; chips get 48 px height via theme).
- Contrast: Primary on Background ≈ 7:1 light (`#315F7D` on `#F7F5F0`),
  Income on Background ≈ 4.5:1 light; dark tokens checked the same way
  before approval of Phase 2.
- Long Arabic/English labels: ellipsis on titles, `Expanded` on rows
  (already the pattern — keep it).
- RTL first, LTR verified: the app already flips direction via locale;
  after the token change, verify both locales on Home, Transactions, and
  Settings.

---

## 6. Implementation phases 2–5

- **Phase 2 — Design System:** rewrite `AppTheme` tokens + `ColorScheme`
  mappings (§2), add the component themes, retune the category picker
  palette (D1), remove the `Colors.white` pie-label bug. Verify: analyze
  clean, 219 tests pass, both themes render (manual check on device).
- **Phase 3 — Main Dashboard:** rebuild `home_page.dart` layout per §3
  (same Cubits, same data, same navigation callbacks), restyle
  `TransactionTile` + `LedgerSection` + `EmptyState`, restyle the shell
  FAB/nav. Verify: existing `home_widget_test.dart` (incl. 360×640
  overflow) updated for new strings/layout; analyze + full tests pass.
- **Phase 4 — Remaining Screens:** apply §4 screen by screen, smallest
  diffs first (Settings, Periods, Categories), then forms and charts.
  No logic touched; widget tests updated only where copy/layout assertions
  change (no test currently asserts colors).
- **Phase 5 — Quality Assurance:** `flutter analyze` clean; `flutter test`
  full suite green (219 baseline, plus any new overflow/widget tests);
  manual pass on a real device: light + dark + system theme, Arabic +
  English, 360 px and large-phone widths, all 5 tabs + all pushed screens,
  add/edit/delete flows, period reset/delete/rename, backup/restore;
  no overflow, no clipped text, no dead buttons. Android APK build is a
  separate known limitation (Gradle daemon needs the `other_tcp` permission
  on this VM, or build on Ali's Mac) — not a redesign gate.

## Definition of Done (from the brief, mapped)

- Entire app follows the new identity (§2–§4) · Light/Dark polished (§2,
  verified in Phase 5) · Home has a clear hierarchy (§3) · All features
  work exactly as before (no logic changes; 219-test baseline must stay
  green) · No calculation/data changes (none planned) · No screens/routes
  removed (all preserved) · RTL/LTR correct (§5) · No overflows/broken
  layouts (overflow tests + manual pass) · App builds successfully
  (analyze + tests; APK build per the known limitation above).

---

## 7. Risks & decisions needing Ali's approval

- **D1 — Category color picker palette.** The 12 saturated picker colors
  clash with the calm blue direction. Proposal: replace with a muted,
  harmonized set (blue/green/coral/amber/neutral family, e.g. softened
  versions of the new tokens + a few muted earth tones). Existing
  categories keep their stored colors; only future picks use the new set.
  The statistics pie and home category bars will still show stored colors.
- **D2 — Greeting.** The brief asks for a simple greeting in the Home
  header. Proposal: time-based greeting from device time ("صباح الخير" /
  "مساء الخير" / "Good morning" / "Good evening"). This is new copy, not a
  new feature — needs 2 new l10n keys.
- **D3 — New l10n keys.** "ملخص أموالك" (home title), greeting (D2), and
  "الرصيد الفعلي" if the balance label is relabeled (D5). Keys are added
  to the ARB files and **regenerated only with Flutter 3.50.2** — never
  3.47.7, which flips `app_localizations.dart` delegates to the stock set
  that does not support Arabic (known recurring issue, documented in
  README; the `material_ui` fork block must survive regeneration).
- **D4 — Home AppBar.** Proposal: drop the plain AppBar on Home in favor
  of the in-body header (branding + greeting + "ملخص أموالك"); all other
  screens keep their AppBars.
- **D5 — Balance label.** Current copy is "الرصيد الإجمالي" (total
  balance). The brief labels it "الرصيد الفعلي" (actual balance). Proposal:
  relabel to "الرصيد الفعلي" to match the brief and to distinguish it from
  the period net.
- **D6 — FAB shape.** Keep the existing extended FAB with label
  ("إضافة معاملة", `centerFloat`) — restyled in Primary. Alternative: a
  circular FAB. Proposal is to keep the current pattern.
- **D7 — No progress indicator for open-ended periods.** Confirmed: none
  exists today and none will be added; the period card shows dates/status
  only.
- **Risk — `fl_chart` theming.** Chart colors come from the theme at build
  time; the pie's per-category colors are user data and cannot be fully
  harmonized (see D1). Tooltip text colors must be re-checked in dark mode.
- **Risk — `material_ui` fork.** The app imports `material_ui` (not stock
  `flutter/material.dart`) for Arabic localizations. The redesign uses only
  standard Material 3 theming APIs, so no fork-specific work is expected;
  if a component theme API differs, it will be flagged in Phase 2, not
  worked around silently.
- **Out of scope (explicitly not added):** notification icon, balance
  show/hide, any new feature, any functional change. Any UI improvement
  found during implementation that would need a functional change will be
  listed here and approved before it is built.
