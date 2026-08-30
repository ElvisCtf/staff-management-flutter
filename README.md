# Staff Management — Flutter

A Flutter app with a **Login** screen and a paginated **Staff Directory**, built
with an MVVM + Repository architecture.

## Requirements met

- Email + password login against `reqres.in`, client-side validation, masked
  password (toggle), loading state, API error banner with OK/Retry.
- Staff directory: token display (maskable), staff list (avatar, name, email),
  infinite "load more" pagination that appends without re-rendering, logout.

## Prerequisites

- Flutter `3.47+` (`flutter --version`)
- iOS: Xcode 15+ (Swift Package Manager — enabled by default, no CocoaPods)
- Android: Android SDK / Studio

## Setup

```bash
flutter pub get
```

## API key (secure)

The API key is **never** committed. It lives in a gitignored `.env` file.

```bash
cp .env.example .env      # then set API_KEY=<your-key>
```

The run wrapper injects it at build time via `--dart-define` (nothing else
needs to change):

```bash
./tool/run.sh             # = flutter run --dart-define=API_KEY=...
```

Alternatively, run manually:

```bash
flutter run --dart-define=API_KEY=your-key-here
```

## Build & run

```bash
./tool/run.sh                 # device/simulator (uses .env)
flutter build apk             # Android release
flutter build ios --dart-define=API_KEY=your-key-here   # iOS release
```

## Test & analyze

```bash
flutter analyze     # must be clean
flutter test        # unit + widget tests (mocked, no real API/network)
```

## Architecture

See [`AGENTS.md`](AGENTS.md) for the layering, conventions, and definition of
done. See [`docs/AGENTIC_CODING.md`](docs/AGENTIC_CODING.md) for how agentic
coding was used to build this app.

## Project layout

```
lib/
├── config/     core/{network,result,di}
├── data/       {models,services,repositories}
├── domain/     models
└── ui/         core  router  login  staff_directory
```
