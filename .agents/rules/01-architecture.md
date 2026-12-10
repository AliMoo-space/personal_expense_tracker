---
trigger: always_on
description: "Mandatory Feature-First Clean Architecture and file-organization rules for Serv5 Hub."
---

# Feature-First Clean Architecture

Follow the canonical project rules in
`.github/copilot-instructions.md`. The following structure is mandatory for
every new feature and for feature refactors:

```text
lib/features/<feature_name>/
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
        ├── <screen_name>_view.dart
        └── widgets/
```

## Automatic Refactoring

For every feature modification, implementation, or extension, inspect the
affected code and apply necessary structural refactoring automatically. Keep
the feature self-contained, preserve its behavior, and limit changes to the
affected feature and directly related dependencies. Reuse existing
implementations rather than duplicating widgets, classes, or logic.

Every independent screen must remain in its own descriptive
`*_view.dart` file. Keep its implementation there; do not create
`*_body.dart` files. Extract only reusable or sufficiently complex widgets
into `presentation/view/widgets/`, keeping files focused and responsibilities
separated. Update imports and dependencies after changes, then run
`flutter analyze` and relevant focused tests.

## Mandatory boundaries

- Data owns external integrations, data sources, models, serialization, and
  repository implementations.
- Domain owns pure Dart entities, repository contracts, and use cases. Domain
  must not import Flutter or concrete external services.
- Presentation owns Cubits/states in `manager/` and views/widgets in `view/`.
  Widgets must not contain business logic.
- Use the dependency flow:
  `View → Cubit → Use Case → Repository Contract → Repository Implementation
  → Data Source`.
- Use `flutter_bloc`/Cubit and `getIt` according to the existing project
  patterns. Do not introduce alternate state-management or DI systems.

## Screens and naming

- One independent screen per file.
- Name every independent screen file `<screen_name>_view.dart`.
- Keep the screen implementation directly inside its View file. Do not create
  `<screen_name>_body.dart` files or split a screen into View and Body files
  unnecessarily.
- Keep feature widgets in `presentation/view/widgets/`.
- Extract widgets only when they are reusable, sufficiently complex, or have a
  clear independent responsibility. Keep small, tightly coupled widgets
  together.
- Use `snake_case` files and descriptive matching PascalCase types.

The Home feature is the placement reference for feature-local presentation
code. New files must use `datasource`, `repo`, and `usecases`; do not introduce
the alternate directory names `data_sources`, `repos`, or `use_case`.

## Shared code

Use `lib/core/` only for code genuinely shared by multiple features. Reuse
existing core navigation, networking, failure, theming, localization,
responsive-sizing, feedback-widget, and dependency-injection helpers.
