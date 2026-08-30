# AGENTS.md — Staff Management Flutter App

Guidance for human and AI agents working on this repository.

## Engineering goal

Build a secure, production-quality Flutter app with two screens:

1. **Login** — email + password form, client-side validation, masked password,
   loading indicator, API error handling with an error banner, routes to the
   Staff Directory on success.
2. **Staff Directory** — shows the session token (maskable), a paginated list of
   staff (avatar, name, email), and "load more" infinite scroll that appends
   pages without re-rendering the whole list. Logout returns to Login.

See `assignment.md` for the authoritative requirements.

## Architecture (MVVM + Repository, feature-based UI)

Strict separation of concerns. **Never** mix UI rendering with business logic
or data fetching.

```
lib/
├── config/         # Environment / API key access (reads --dart-define values)
├── core/
│   ├── network/    # ApiClient: HTTP wrapper, headers, timeout, error mapping
│   ├── result/     # Sealed Result<T> + Failure types (no raw exceptions leak out)
│   └── di/         # get_it service locator registration
├── data/
│   ├── models/     # Raw API DTOs (fromJson factories)
│   ├── services/   # Thin wrappers over ApiClient per endpoint
│   └── repositories/ # Interfaces + impls; map DTO -> domain, caching, paging
├── domain/
│   └── models/     # Clean, immutable domain models (what the UI consumes)
└── ui/
    ├── core/       # Shared widgets, theme, typography
    ├── router/     # Named routes / onGenerateRoute
    ├── login/              # LoginView + LoginViewModel
    └── staff_directory/    # StaffDirectoryView + StaffDirectoryViewModel
```

- **UI layer:** `ChangeNotifier` ViewModels expose immutable state; lean Views
  bind via `ListenableBuilder`.
- **Data layer:** Repository pattern = single source of truth; transforms raw
  API models into domain models; owns paging/error handling.
- **Logic layer:** Use Cases are intentionally omitted (app logic is thin and
  lives cleanly in ViewModels/Repositories). Add a `domain/use_cases/` class
  only if logic grows complex or must be reused across ViewModels.

## Conventions

- Immutable models: all fields `final`; provide `fromJson` factories.
- Repositories depend on abstractions (interfaces) injected via constructor.
- Long-lived dependencies (ApiClient, services, repositories, SessionStore) are
  registered once in `core/di/injector.dart` (get_it). ViewModels are built at
  each feature's composition-root `*Screen` and passed into the lean `*View`;
  the View observes them with `AnimatedBuilder`/`ListenableBuilder`.
- Every network call returns `Result<T>`; ViewModels never `throw` to the UI.
- Follow `flutter_lints`; `flutter analyze` must be clean before committing.

## Definition of done (per feature)

1. `flutter analyze` → zero errors/warnings.
2. `flutter test` → all unit tests pass.
3. No widget can crash the app: guard nulls, handle image/async failures.
4. Unit tests cover ViewModel state transitions and Repository mapping/errors.

## Commit workflow

Feature-branch strategy, Conventional Commits, all work local (no `git push`):
`main` (Phase 0/1 baseline) → `feature/login` → merge → `feature/staff-directory`
→ merge → finalize on `main`. Each commit is self-contained: analyze + test pass
before it is created.

## SECURITY — API key handling (CRITICAL)

- The API key lives **only** in the gitignored `.env` file and is injected at
  build time via `--dart-define` (see `tool/run.sh`).
- **Never** hardcode the key in Dart, commit `.env`, or echo its value in logs,
  tests, or docs.
- `.env.example` holds a placeholder only.
- Agents MUST NOT run `git add -f .env`, `git push`, or any command that would
  expose the secret.
