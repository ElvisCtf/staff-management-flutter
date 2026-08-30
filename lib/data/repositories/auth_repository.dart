import '../../core/result/result.dart';
import '../../core/session/session_store.dart';
import '../../domain/models/auth_session.dart';
import '../models/login_models.dart';
import '../services/auth_service.dart';

/// Repository abstraction — the ViewModel depends only on this.
abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });
}

/// Concrete repository: orchestrates the service, maps DTO -> domain, and
/// persists the successful session into the in-memory [SessionStoreSink].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.service,
    required this.sessionSink,
  });

  final AuthService service;
  final SessionStoreSink sessionSink;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    final result = await service.login(
      LoginRequest(email: email, password: password),
    );

    return result.map((dto) {
      final session = AuthSession(token: dto.token);
      sessionSink.save(session);
      return session;
    });
  }
}
