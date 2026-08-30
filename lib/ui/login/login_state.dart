import '../../core/result/failure.dart';
import '../../domain/models/auth_session.dart';

enum LoginStatus { idle, loading, success, error }

/// Immutable snapshot of the Login screen's presentation state.
class LoginState {
  const LoginState({
    this.status = LoginStatus.idle,
    this.failure,
    this.session,
    this.passwordVisible = false,
  });

  final LoginStatus status;
  final Failure? failure;
  final AuthSession? session;
  final bool passwordVisible;

  bool get isLoading => status == LoginStatus.loading;

  /// Message shown in the error banner (null when no error).
  String? get errorMessage =>
      status == LoginStatus.error ? failure?.message : null;

  /// Banner action label: Retry for transient failures, OK otherwise.
  String? get errorActionLabel => status == LoginStatus.error
      ? (failure?.isRetryable ?? false ? 'Retry' : 'OK')
      : null;

  LoginState copyWith({
    LoginStatus? status,
    Failure? failure,
    AuthSession? session,
    bool? passwordVisible,
  }) {
    return LoginState(
      status: status ?? this.status,
      failure: failure ?? this.failure,
      session: session ?? this.session,
      passwordVisible: passwordVisible ?? this.passwordVisible,
    );
  }

  LoginState clearedError() => const LoginState(status: LoginStatus.idle);
}
