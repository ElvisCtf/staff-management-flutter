# Staff Management App

A secure, user-friendly Flutter mobile app for the People Department featuring
an email/password login and a paginated staff directory.

Built with **feature-based MVVM + Clean Architecture**, **`ChangeNotifier`
ViewModels** (Flutter-native, no extra state package), **`get_it`** dependency
injection, **`package:http`**, and **`onGenerateRoute`** navigation. See
[`AGENTS.md`](./AGENTS.md) for the full engineering contract and AI-agent entry
point, and [`docs/AGENTIC_CODING.md`](./docs/AGENTIC_CODING.md) for the
agentic-coding walk-through.

## Features

- **Login** — email validation, masked password (letters + digits, 6–10 chars),
  loading indicator + "Logging in..." label, API error banner (OK for bad
  credentials, Retry for transient errors), routes to the staff list on
  success.
- **Staff List** — session token in the header (masked, eye toggle), auto
  pagination that appends pages without re-rendering (fires both on
  scroll-to-bottom **and** when a page cannot fill the viewport), avatar +
  email + first/last name per row, load-more footer hidden on the last page,
  failed appends surface an inline Retry, sign-out via the back arrow.
- **Eye-icon convention (both screens)** — plain eye = currently masked
  (tap to reveal), slashed eye = currently revealed (tap to hide).

## Libraries

| Package | Version | Where | Why |
|---|---|---|---|
| [`http`](https://pub.dev/packages/http) | ^1.6.0 | runtime | Thin HTTP client behind `ApiClient` (timeout + error mapping) |
| [`get_it`](https://pub.dev/packages/get_it) | ^9.2.1 | runtime | Service locator for DI (ApiClient, services, repositories, SessionStore) |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | ^1.0.8 | runtime | iOS icon set |
| [`mocktail`](https://pub.dev/packages/mocktail) | ^1.0.5 | dev | Mocks for ViewModel/service/repository unit tests |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | ^6.0.0 | dev | Static analysis rules (`flutter analyze` must be clean) |

State management intentionally uses the framework's `ChangeNotifier` +
`ListenableBuilder`/`AnimatedBuilder` — zero extra dependency for a two-screen
app. Immutable state classes replace code-gen (no `freezed`/`build_runner`).

## Architecture

```
UI        Views (lean widgets) + ChangeNotifier ViewModels   lib/ui/
   │  ↓ constructor-injected repositories (interfaces)
Data      Repositories (DTO → domain, paging) + Services + ApiClient
   │  ↓
Domain    AuthSession, StaffMember, StaffPage (immutable, == by value)
Core      sealed Result<T>/Failure, DI (get_it), SessionStore, Env config
```

Every network call returns `Result<T>` — exceptions never reach ViewModels,
and ViewModels never throw at the UI. Full layer map and conventions:
[`AGENTS.md`](./AGENTS.md).

## Prerequisites

| Requirement | Minimum | Tested with |
|---|---|---|
| Flutter SDK (stable) | 3.44+ (SwiftPM support) | **3.47.2** (SwiftPM on by default) |
| Dart SDK | 3.13+ (`sdk: ^3.13.2` in pubspec) | 3.13.2 |
| macOS + Xcode (iOS) | Xcode 15+ — **no CocoaPods**, iOS integration is Swift Package Manager (no `ios/Podfile`) | Xcode 26.3 |
| Android Studio (Android) | JDK **17+** (`VERSION_17` compile target; runs on newer JDKs) | JDK 25, recent Android SDK |
| Network | HTTPS access to `https://reqres.in` (login endpoint uses `?delay=5` on purpose so the spinner is visible) | — |

Verify your toolchain before debugging anything else:

```bash
flutter --version    # expect 3.44 or newer on stable
java -version        # expect 17 or newer for Android builds
```

## Getting Started (clone → run)

```bash
git clone <this-repo> && cd staff-management-flutter
flutter pub get
```

**1. Provide the API key (required).** The key is never committed; it lives in
a gitignored `.env` injected at build time:

```bash
cp .env.example .env     # then set API_KEY=<the key from your maintainer>
```

**2. Run:**

```bash
./tool/run.sh            # = flutter run --dart-define=API_KEY=<key from .env>
```

Prefer a manual command:

```bash
flutter devices                                   # list available targets
flutter run -d <device-id> --dart-define=API_KEY=<key>
```

### Test credentials (reqres.in)

| Email | Password |
|---|---|
| `eve.holt@reqres.in` | `cityslicka` |

## Build for Release

```bash
flutter build apk --release --dart-define=API_KEY=<key>
flutter build ios --release --dart-define=API_KEY=<key>
# Simulator artifact / CI without signing assets: add --no-codesign
```

## Test & Analyze

```bash
flutter analyze                            # must be zero issues
flutter test                               # all 82 tests, no network used
flutter test test/core                     # Result mapping + ApiClient error translation
flutter test test/data                     # auth/staff service + repository
flutter test test/domain                   # validators-independent model logic
flutter test test/ui/login                 # validators, LoginViewModel states, LoginView widgets
flutter test test/ui/staff_directory       # pagination semantics, StaffDirectoryView widgets
flutter test test/app_integration_test.dart  # end-to-end via fake HTTP through get_it
```

The suite covers:

- Validator regexes (email format; password `[A-Za-z0-9]{6,10}`, no digit required)
- Transport-error mapping (`SocketException`/timeout → `NetworkFailure`) and status → `Failure` codes
- Repository success/failure paths, DTO→domain mapping, session persistence on login
- ViewModel transitions: idle→loading→success/error, retry/dismiss, append-only paging,
  duplicate `loadMore` guards, last-page stop, past-end empty pages
- Widget rendering: login form + field errors, spinner label, error banner OK/Retry,
  eye-icon convention; staff list with masked token + toggle, auto-load (short & long lists),
  empty state, initial-error Retry, logout
- Integration: full boot → login → directory → page-2 auto-append → logout → login, all on a
  `MockClient` (tests pass offline)

## Troubleshooting

- **API request sent without the `x-api-key` header** → you ran plain
  `flutter run` instead of `./tool/run.sh` (no `.env` → no `--dart-define`).
- **`Invalid email or password.` banner on every attempt** → wrong credentials
  (use the table above) or a non-2xx API response; see the failure mapping in
  `failureForStatus`.
- **`./tool/run.sh: .env not found`** → step 1 of Getting Started was skipped.
- **iOS build fails mentioning Pods** → your Flutter is < 3.44 (SwiftPM is the
  default integration); upgrade Flutter, or run `flutter clean` then
  `flutter pub get`.
- **Android Gradle error about Java versions** → JDK 17+ is required
  (`java -version`); pin one via `export JAVA_HOME=$(/usr/libexec/java_home -v 17)`.
- **iOS Simulator never offers AutoFill suggestions** — expected: the save
  prompt works, but suggestion fill requires iCloud Keychain (works on a real
  device). Not a bug; autofill hints are additive only.

## Project Conventions

- **Commits** — strict [Conventional Commits](https://www.conventionalcommits.org/) with scope (`feat(login): …`).
- **Branching** — `main` for bootstrap/core/polish, `feature/<name>` for feature slices, `fix/<name>` for cleanups; merged into `main` **only after human review of the running app**.
- **No `git push`** — local-only development.
- **Self-verification** — `flutter analyze` + `flutter test` must pass before any commit or merge.
- **No comments** in code unless explicitly requested.

See [`AGENTS.md`](./AGENTS.md) for the full agent contract.
