import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';
import 'login_state.dart';

/// Presentation + logic for the Login screen. Knows nothing about widgets.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this.authRepository});

  final AuthRepository authRepository;

  LoginState _state = const LoginState();
  LoginState get state => _state;

  // Remembered so "Retry" can resend without the form.
  String _lastEmail = '';
  String _lastPassword = '';

  /// Performs a login attempt. No-op if a request is already in flight.
  Future<void> login({required String email, required String password}) async {
    if (_state.isLoading) return;
    _lastEmail = email.trim();
    _lastPassword = password;
    await _run();
  }

  /// Re-attempts the most recent credentials (banner "Retry").
  Future<void> retry() async {
    if (_lastEmail.isEmpty) return;
    await _run();
  }

  /// Dismisses the error banner (banner "OK").
  void dismissError() {
    if (_state.status != LoginStatus.error) return;
    _state = const LoginState();
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _state = _state.copyWith(passwordVisible: !_state.passwordVisible);
    notifyListeners();
  }

  Future<void> _run() async {
    _state = _state.copyWith(status: LoginStatus.loading);
    notifyListeners();

    final result = await authRepository.login(
      email: _lastEmail,
      password: _lastPassword,
    );

    // Guard against notify-after-dispose if the screen was popped mid-request.
    _state = result.when(
      onSuccess: (session) => LoginState(
        status: LoginStatus.success,
        session: session,
        passwordVisible: _state.passwordVisible,
      ),
      onFailure: (failure) => LoginState(
        status: LoginStatus.error,
        failure: failure,
        passwordVisible: _state.passwordVisible,
      ),
    );
    notifyListeners();
  }
}
