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
| 3 | Staff Directory feature + tests | feature/staff-directory | `feat(staff)` data layer, `feat(staff)` presentation |
| 4 | Navigation & session integration | main | |
| 5 | Polish, hardening, docs | main | |

> This table is updated by the agent as each phase lands, showing the direct
> link between agent decisions and Git history.
