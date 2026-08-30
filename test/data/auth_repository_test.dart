import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/core/session/session_store.dart';
import 'package:staff_management_flutter/data/models/login_models.dart';
import 'package:staff_management_flutter/data/repositories/auth_repository.dart';
import 'package:staff_management_flutter/data/services/auth_service.dart';
import 'package:staff_management_flutter/domain/models/auth_session.dart';

class _MockAuthService extends Mock implements AuthService {}

class _MockSessionSink extends Mock implements SessionStoreSink {}

void main() {
  late _MockAuthService service;
  late _MockSessionSink sink;
  late AuthRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(const LoginRequest(email: 'a@b.com', password: 'pw'));
    registerFallbackValue(const AuthSession(token: 'fallback'));
  });

  setUp(() {
    service = _MockAuthService();
    sink = _MockSessionSink();
    repo = AuthRepositoryImpl(service: service, sessionSink: sink);
  });

  void stubService(Result<LoginResponseDto> result) {
    when(() => service.login(any())).thenAnswer((_) async => result);
  }

  test('maps DTO to domain AuthSession', () async {
    stubService(const Success(LoginResponseDto(token: 'tok-123')));
    final r = await repo.login(email: 'a@b.com', password: 'pw');

    expect(r.dataOrNull, const AuthSession(token: 'tok-123'));
  });

  test('persists session on success', () async {
    stubService(const Success(LoginResponseDto(token: 'tok')));
    await repo.login(email: 'a@b.com', password: 'pw');

    verify(() => sink.save(const AuthSession(token: 'tok'))).called(1);
  });

  test('does NOT persist on failure and propagates failure', () async {
    stubService(const FailureResult<LoginResponseDto>(AuthFailure()));
    final r = await repo.login(email: 'a@b.com', password: 'bad');

    expect(r.failureOrNull, isA<AuthFailure>());
    verifyNever(() => sink.save(any()));
  });

  test('passes trimmed credentials to the service request', () async {
    stubService(const Success(LoginResponseDto(token: 't')));
    await repo.login(email: 'x@y.com', password: 'secret');

    final req =
        verify(() => service.login(captureAny())).captured.single
            as LoginRequest;
    expect(req.email, 'x@y.com');
    expect(req.password, 'secret');
  });
}
