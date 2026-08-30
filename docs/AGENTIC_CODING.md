# Agentic Coding Log

This document demonstrates **how AI agents were used** during development of the
Staff Management app: the prompts, the agent's plan/reasoning, guardrails, and
the resulting commits per phase.

## Workflow overview

- **Plan-first:** The task began in a read-only planning mode. The agent analyzed
  `assignment.md`, produced a structured implementation plan (architecture,
  dependencies, phases, edge cases), and waited for human approval before any
  code was written.
- **Human-in-the-loop approvals:** Assumptions (password rules, in-memory
  session, token masking) were surfaced as explicit questions and approved.
- **Feature-branch execution:** Work split across `main`, `feature/login`,
  `feature/staff-directory` with self-verification (`flutter analyze` +
  `flutter test`) gating every commit/merge.
- **Review gates on the running app:** the human ran the app on a simulator and
  requested UI changes (center the LOGIN title; bias the form toward the top);
  fixes were committed on the open feature branch and only then merged after
  explicit approval.

## Agent guardrails applied

- Never committed the API key; enforced via gitignored `.env` + `--dart-define`.
- MVVM + Repository separation (per Flutter architecture skill).
- Every network call returns a sealed `Result<T>` — no exceptions leak to UI.
- "No widget can crash the app": null guards, image `errorBuilder`, `mounted`
  checks.

## Phases & commits

| Phase | Scope | Branch | Key commits |
|------|-------|--------|-------------|
| 0 | Scaffold, docs, secrets config | main | `chore: scaffold flutter project, docs, and secure env config` |
| 1 | Core: Result, ApiClient, theme, DI | main | `feat(core): add network, result and DI foundations` |
| 2 | Login feature + tests | feature/login | `feat(auth)`, `feat(login)`, `fix(login)` x2 → merge |
| 3 | Staff Directory feature + tests | feature/staff-directory | `feat(staff)` x2, `fix(staff)` auto-load → merge |
| 4 | Navigation, crash guards, integration tests | main | `feat(app): add global crash guards and end-to-end integration tests` |
| 5 | Polish, format, docs | main | _(this phase)_ |

## Review-driven corrections (human feedback loop)

The human reviewer ran the app on iOS + Android simulators and filed concrete
issues, each fixed with tests before re-review:

1. **LOGIN title centering** — `fix(login): center LOGIN title horizontally`.
2. **Form too low** — `fix(login): bias login form toward top`.
3. **Premature merge discipline** — history was rewritten so `feature/login`
   merged once at its final tip; rule adopted: never merge a feature branch to
   `main` without explicit approval.
4. **"Load more" not appearing** — root-caused to page-1 content being shorter
   than the viewport (scroll listener could never fire) →
   `fix(staff): auto-load next page without manual press` (post-frame
   bottom-proximity check + passive footer, auto-trigger on both short and long
   lists).
5. **Eye-icon convention mismatch** (password field vs. token toggle) — fixed
   on `fix/ui-adjustment` to one action-based rule everywhere: plain eye =
   masked, slashed eye = revealed; icon-state regression assertions added to
   both toggle tests.

This log demonstrates the agent producing a plan, self-verifying with
`flutter analyze` + `flutter test` before every commit, and iterating against
human runtime review.

> This table is updated by the agent as each phase lands, showing the direct
> link between agent decisions and Git history.
