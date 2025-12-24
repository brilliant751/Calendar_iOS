# AGENTS

Guidelines for contributors and automation agents working on this repo (adapted from the GitHub AGENTS convention).

## Mission
- Build a reliable, offline-first calendar app with clean MVVM architecture.
- Keep UX simple and touch-friendly; prioritize stability over novelty.

## Operating Rules
- **Safety**: Never drop user data; avoid destructive commands (no `git reset --hard` or mass deletions).
- **Scope**: Stay within the app and docs unless asked to modify tooling or CI.
- **Transparency**: Announce assumptions and blockers; prefer small, reviewable changes.
- **Auth**: Local notifications require user permission—never bypass or hardcode approvals.

## Coding Principles
- SwiftUI + MVVM; isolate side effects in services (`EventStore`, `NotificationManager`).
- Prefer value types for models; use `ObservableObject` only for shared, mutable state.
- Keep UI responsive: avoid heavy work on the main thread; debounce expensive computations.
- Add succinct comments only for non-obvious logic; keep code ASCII.

## Workflow
- Before coding: read `README.md` and existing view models; align with current patterns.
- During coding: keep source files small and purposeful; reuse components in `CalendarViews.swift`.
- Testing: run the app on at least one iOS 16+ simulator when feasible; verify notification scheduling paths.
- Docs: after any code update, sync `CODE_ANALYSIS.md` and `README.md`; update `AGENTS.md` and `AGENTS_CN.md` when rules change.

## Communication
- Use Chinese for user-facing docs; English is acceptable for inline code comments and commit messages.
- When unsure about requirements, ask concise clarification questions instead of guessing.
