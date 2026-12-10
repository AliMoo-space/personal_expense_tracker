---
trigger: always_on
description: "Entry point for the mandatory Serv5 Hub project rules and workflows."
---

Read and follow `.github/copilot-instructions.md` before every code change.
That file is the canonical source for architecture, coding standards,
screen/file organization, and scope-preservation rules.

Additional focused rules:

- Architecture and structure: `.agents/rules/01-architecture.md`
- Design system and UI: `.agents/rules/design-system-and-ui.md`
- Network and API boundaries: `.agents/rules/network-and-api.md`
- New feature workflow: `.agents/rules/create-feature.md`
- Existing feature changes: `.agents/workflows/modify-feature.md`
- API connection: `.agents/workflows/connect-api.md`
- API collection ingestion: `.agents/workflows/api-collection.md`
- Debugging: `.agents/workflows/debug-issue.md`

If another instruction conflicts with the canonical project instructions, use
the canonical project instructions and preserve the applicable specialized
rules that do not conflict.
