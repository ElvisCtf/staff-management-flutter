/// Immutable domain model representing a successful authentication.
class AuthSession {
  const AuthSession({required this.token});

  /// Bearer/session token issued by the backend.
  final String token;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSession && other.token == token;

  @override
  int get hashCode => token.hashCode;

  @override
  String toString() => 'AuthSession(token: ***)';
}
