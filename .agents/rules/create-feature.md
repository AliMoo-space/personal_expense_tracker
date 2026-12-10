---
trigger: model_decision
description: "Mandatory inside-out workflow for creating a Feature-First Clean Architecture feature."
---

# Create Feature Workflow

Read `.github/copilot-instructions.md` and
`.agents/rules/01-architecture.md` first. Do not create application code until
the feature boundary, screens, and affected shared services are understood.

## Required execution order

1. **Domain:** Create pure Dart entities under `domain/entities/`, repository
   contracts under `domain/repo/`, and use cases under `domain/usecases/`.
2. **Data:** Create models under `data/models/`, data sources under
   `data/datasource/`, and repository implementations under `data/repo/`.
3. **Presentation:** Create Cubits/states under `presentation/manager/`.
   Create one `<screen_name>_view.dart` per independent screen and keep each
   screen implementation directly in that file. Put only reusable, complex,
   or independently responsible widgets under `presentation/view/widgets/`;
   do not create separate screen body files.
4. **Wiring:** Register dependencies through the existing `getIt` pattern,
   add routes through the existing GoRouter files, and add localization keys
   to `ar.json` and `en.json` when needed.
5. **Verification:** Confirm the dependency direction, domain purity, screen
   boundaries, loading/empty/error states, and focused tests or analysis.

## Implementation rules

- Keep business logic out of views and widgets.
- Cubits depend on use cases, not repositories or data sources.
- Models implement the project’s serialization and entity-mapping pattern.
- Use existing core services and helpers before adding abstractions.
- Do not change unrelated behavior, UI design, API contracts, or integrations.
- Do not introduce alternate directory names such as `data_sources`, `repos`,
  or `use_case`.
