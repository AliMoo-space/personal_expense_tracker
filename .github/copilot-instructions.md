# Serv5 Hub Project Instructions

These are mandatory project-wide instructions for every new implementation,
refactoring, bug fix, and feature modification. Inspect the applicable
workflow before changing code and preserve existing behavior unless the task
explicitly requires a behavior change.

## Workflow Protocol

Before writing or modifying code:

1. Inspect the relevant workflow in `.agents/workflows/`.
2. Follow its execution order and required impact analysis.
3. Check existing feature, core, state-management, and dependency-injection
   patterns before introducing an abstraction.
4. Keep the change limited to the requested scope.

Use these workflows:

- New feature: `.agents/rules/create-feature.md`
- Existing feature or screen: `.agents/workflows/modify-feature.md`
- API integration: `.agents/workflows/connect-api.md`
- API collection ingestion: `.agents/workflows/api-collection.md`
- Bug or unexpected behavior: `.agents/workflows/debug-issue.md`

## Automatic Refactoring Standards

Whenever modifying, implementing, or extending a feature, first inspect the
affected code and refactor it when necessary to preserve clean, maintainable,
and consistent structure. Apply these rules automatically; do not wait for a
separate refactoring request:

1. Keep every feature self-contained under `lib/features/<feature_name>/`,
   using the established Data, Domain, and Presentation Clean Architecture
   layers.
2. Give every independent screen its own descriptively named
   `presentation/view/<screen_name>_view.dart` file.
3. Keep screen implementation in its View file; never create separate
   `<screen_name>_body.dart` files.
4. Extract reusable or sufficiently complex widgets into appropriately named
   files under the feature's `presentation/view/widgets/` directory.
5. Keep files focused, responsibilities separated, and naming consistent.
6. Reuse and improve existing implementations instead of duplicating widgets,
   classes, or logic.
7. Refactor touched code whenever structural improvement is necessary, without
   waiting for an explicit refactoring request.
8. Preserve existing business logic, API behavior, navigation, and UI
   functionality unless the task explicitly requires a change.
9. Limit refactoring to the affected feature and directly related
   dependencies; avoid unrelated changes and unnecessary abstractions.
10. After refactoring, update affected imports and dependencies, run
    `flutter analyze`, and run the relevant focused tests.

## Mandatory Feature-First Clean Architecture

Every feature under `lib/features/<feature_name>/` must follow this structure:

```text
lib/
└── features/
    └── feature_name/
        ├── data/
        │   ├── datasource/
        │   ├── models/
        │   └── repo/
        ├── domain/
        │   ├── entities/
        │   ├── repo/
        │   └── usecases/
        └── presentation/
            ├── manager/
            └── view/
                ├── feature_view.dart
                └── widgets/
```

The Home feature is the reference for keeping a feature self-contained under
`lib/features/<feature_name>/` and placing its UI under
`presentation/view/`. New code must use the explicit names above:
`datasource`, `repo`, and `usecases`. Existing names may be preserved
temporarily when changing unrelated code, but new files must not introduce
alternate spellings such as `data_sources`, `repos`, or `use_case`.

### Layer boundaries

- **Data** contains data sources, API/storage integration, models,
  serialization, and repository implementations.
- **Domain** contains pure Dart entities, repository contracts, and use cases.
  It must not import Flutter, APIs, storage, or external-service
  implementations.
- **Presentation** contains Cubits/states in `manager/` and views/widgets in
  `view/`. UI observes state and delegates business operations to use cases;
  business logic must not live in widgets.
- The intended dependency direction is:
  `View → Cubit → Use Case → Repository Contract → Repository Implementation
  → Data Source`.
- Put code in `lib/core/` only when it is genuinely shared across features.

## Screen and Widget Organization

- Every independent screen has its own clearly named file.
- Use one `<screen_name>_view.dart` file for each independent screen. Keep the
  screen's UI implementation directly in that View file.
- Do not create separate `<screen_name>_body.dart` files or split a screen into
  View and Body files unnecessarily.
- Put feature-specific widgets in `presentation/view/widgets/`.
- Extract widgets into separate files only when they are reusable,
  sufficiently complex, or have a clear independent responsibility. Keep
  small, closely related widgets together.
- Do not combine multiple independent screens in one file.
- Use meaningful, consistent `snake_case` file names and matching
  `PascalCase` types (`LoginView`, `RegisterView`, and so on).

## Code Quality and Project Standards

- Follow SOLID principles, Effective Dart, and strict Clean Architecture
  boundaries.
- Keep responsibilities separated between Data, Domain, and Presentation.
- Avoid large files, duplicated code, deeply nested widget trees, and
  unnecessary abstractions or over-engineering.
- Prefer composition and reusable components only where they provide genuine
  value.
- Remove dead code, unused imports, and redundant implementations in touched
  files.
- Use `flutter_bloc`/Cubit for feature and app state. Cubits depend on use
  cases, never directly on repositories or data sources.
- Use `getIt` and the existing dependency-injection registration pattern.
- Use GoRouter and the existing routing files and extensions.
- Use existing core theming, spacing, responsive sizing, feedback widgets,
  localization, and error/failure mapping patterns.
- Do not hardcode user-facing strings; add localization keys to Arabic and
  English translation files.
- Prefer `const`, dispose lifecycle-dependent controllers, and minimize
  rebuilds.
- Do not add dependencies or alternate state-management, routing, or DI
  systems without explicit approval.

## Scope and Preservation

- Preserve application behavior, UI design, API contracts, and backend
  integrations unless explicitly asked to change them.
- Do not refactor application code while only updating instructions.
- Do not delete existing functionality or make unrelated changes.
- Keep existing naming where changing it would be unrelated, while applying
  the mandatory structure to all new features and planned refactors.

## Completion Checklist

Before completing a code task, verify that:

- The relevant workflow was followed.
- New or refactored feature files follow the required structure.
- Screen boundaries and widget extraction rules are respected.
- Domain code remains pure Dart.
- State, DI, routing, localization, and failure handling use project patterns.
- Existing behavior is preserved and focused tests, analysis, or formatting
  checks pass as appropriate.
