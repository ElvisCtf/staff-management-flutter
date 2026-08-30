import '../../domain/models/auth_session.dart';

/// Write-side abstraction over the active session, implemented by
/// [SessionStore]. Data-layer classes depend on this narrow interface instead
/// of the concrete store.
abstract interface class SessionStoreSink {
  void save(AuthSession session);
}

/// In-memory store for the current auth session (single source of truth).
///
/// Session is intentionally NOT persisted: relaunching the app returns to the
/// Login screen (approved assumption).
class SessionStore implements SessionStoreSink {
  AuthSession? _session;

  AuthSession? get current => _session;

  bool get isAuthenticated => _session != null;

  @override
  void save(AuthSession session) => _session = session;

  void clear() => _session = null;
}
