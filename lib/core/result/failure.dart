/// Domain-level descriptions of things that can go wrong, so UI never has to
/// inspect raw exceptions or HTTP codes.
sealed class Failure {
  const Failure();

  /// User-facing message shown in the error banner.
  String get message;

  /// Whether offering a "Retry" action makes sense (transient errors do).
  bool get isRetryable;
}

/// 4xx authentication/authorization problems (bad credentials).
final class AuthFailure extends Failure {
  const AuthFailure([this.message = 'Invalid email or password.']);

  @override
  final String message;

  @override
  bool get isRetryable => false;
}

/// 5xx / unexpected responses.
final class ServerFailure extends Failure {
  const ServerFailure([this.message = 'Server Error']);

  @override
  final String message;

  @override
  bool get isRetryable => true;
}

/// Connectivity problems: timeouts, DNS, socket, offline.
final class NetworkFailure extends Failure {
  const NetworkFailure([this.message = 'Server Error']);

  @override
  final String message;

  @override
  bool get isRetryable => true;
}

/// A well-formed response that we could not decode/understand.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([this.message = 'Something went wrong']);

  @override
  final String message;

  @override
  bool get isRetryable => false;
}
