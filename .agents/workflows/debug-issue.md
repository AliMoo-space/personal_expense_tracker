# /debug-issue Workflow

## Trigger
Use when fixing a crash, UI glitch, or state issue.

## Diagnosis Matrix
- **UI_WRONG:** Inspect widget tree → check missing `ScreenUtil` (.w/.h/.r/.sp), unhandled text direction, or hardcoded styling instead of `context.colors` / `FontStyles`.
- **STATE_ISSUE:** Trace all `emit()` in Cubit inside `presentation/manager/` → verify `buildWhen` in `BlocBuilder` / `BlocSelector`.
- **API_FAILURE:** Check `api_end_points.dart`, `ApiService` logs, and verify null-safety in Model `fromJson`.
- **CRASH:** Trace call stack → pinpoint line → apply minimum fix.

## Rule
Provide Root Cause report, change only the failing file, and add `// Fix: [short explanation]`.