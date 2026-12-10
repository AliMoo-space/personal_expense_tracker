# Modify Feature Workflow

Use when editing an existing feature, screen, or feature logic.

## Step 1 — Impact analysis

Before coding, inspect the target feature and document:

- **WILL CHANGE:** exact files and symbols in `data/`, `domain/`, or
  `presentation/`.
- **MIGHT BE AFFECTED:** routes, dependency injection, shared widgets, and
  translations.
- **WILL NOT TOUCH:** unrelated features and application-wide code.

If the change alters architecture or a public API, stop for confirmation before
implementation.

## Step 2 — Minimal implementation

- Inspect the affected feature for necessary structural refactoring before
  editing. Apply the automatic refactoring standards in
  `.github/copilot-instructions.md` without waiting for a separate refactoring
  request.
- Preserve the Data/Domain/Presentation boundaries.
- Keep each independent screen in its own descriptive
  `presentation/view/<screen_name>_view.dart` file.
- Keep each screen's UI implementation directly inside its View file; do not
  create a separate screen body file.
- Keep reusable, sufficiently complex, or independently responsible widgets in
  `presentation/view/widgets/`.
- Do not split small, closely related widgets unnecessarily.
- Keep business logic in use cases/Cubits rather than UI widgets.
- Preserve existing UX, theming, localization, state-management, and
  dependency-injection patterns.
- Do not refactor unrelated code or change API contracts.

## Step 3 — Verification

Update affected imports and dependencies. Run `flutter analyze` and the
relevant focused tests, along with the smallest relevant formatter check.
Confirm that the modified feature still handles its required loading, success,
empty, and error states.
