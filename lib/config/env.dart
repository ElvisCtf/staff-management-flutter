/// Central access point for build-time configuration.
///
/// Values are injected via `--dart-define` (see `tool/run.sh`). The API key is
/// NEVER hardcoded here — it is read from the environment so it stays out of
/// version control.
class Env {
  const Env._();

  /// API key injected at build time via `--dart-define=API_KEY=...`.
  static const String apiKey = String.fromEnvironment('API_KEY');

  /// Base URL for the staff management API.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://reqres.in/api',
  );

  /// Whether a required secret is missing (e.g. app run without `--dart-define`).
  static bool get hasApiKey => apiKey.isNotEmpty;
}
