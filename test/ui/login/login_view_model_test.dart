import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/data/repositories/auth_repository.dart';
import 'package:staff_management_flutter/domain/models/auth_session.dart';
import 'package:staff_management_flutter/ui/login/login_state.dart';
import 'package:staff_management_flutter/ui/login/login_view_model.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repo;
  late LoginViewModel vm;

  setUp(() {
    repo = _MockAuthRepository();
    vm = LoginViewModel(authRepository: repo);
  });

  void stubLogin(Result<AuthSession> result) {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => result);
  }

  test('starts in idle state', () {
    expect(vm.state.status, LoginStatus.idle);
    expect(vm.state.isLoading, isFalse);
    expect(vm.state.errorMessage, isNull);
  });

  test('toggles password visibility', () {
    expect(vm.state.passwordVisible, isFalse);
    vm.togglePasswordVisibility();
    expect(vm.state.passwordVisible, isTrue);
    vm.togglePasswordVisibility();
    expect(vm.state.passwordVisible, isFalse);
  });

  test('emits loading then success and stores session', () async {
    const session = AuthSession(token: 'abc');
    final statuses = <LoginStatus>[];
    vm.addListener(() => statuses.add(vm.state.status));
    stubLogin(const Success(session));

    await vm.login(email: ' eve.holt@reqres.in ', password: 'cityslicka');

    expect(
      statuses,
      containsAllInOrder([LoginStatus.loading, LoginStatus.success]),
    );
    expect(vm.state.session, session);
    // email is trimmed before hitting the repository
    final captured = verify(
      () => repo.login(
        email: captureAny(named: 'email'),
        password: any(named: 'password'),
      ),
    ).captured.single;
    expect(captured, 'eve.holt@reqres.in');
  });

  test('auth failure surfaces non-retryable error with OK action', () async {
    stubLogin(const FailureResult(AuthFailure()));
    await vm.login(email: 'a@b.com', password: 'wrongpw');

    expect(vm.state.status, LoginStatus.error);
    expect(vm.state.errorMessage, 'Invalid email or password.');
    expect(vm.state.errorActionLabel, 'OK');
  });

  test('server failure surfaces retryable error with Retry action', () async {
    stubLogin(const FailureResult(ServerFailure()));
    await vm.login(email: 'a@b.com', password: 'passw0rd');

    expect(vm.state.errorActionLabel, 'Retry');
    expect(vm.state.failure?.isRetryable, isTrue);
  });

  test('dismissError returns to idle', () async {
    stubLogin(const FailureResult(AuthFailure()));
    await vm.login(email: 'a@b.com', password: 'wrongpw');
    expect(vm.state.status, LoginStatus.error);

    vm.dismissError();
    expect(vm.state.status, LoginStatus.idle);
    expect(vm.state.errorMessage, isNull);
  });

  test('retry re-invokes login with last credentials', () async {
    var call = 0;
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {
      call++;
      return call == 1
          ? const FailureResult(NetworkFailure())
          : const Success(AuthSession(token: 'tk'));
    });

    await vm.login(email: 'a@b.com', password: 'passw0rd');
    expect(vm.state.status, LoginStatus.error);

    await vm.retry();
    expect(vm.state.status, LoginStatus.success);
    expect(call, 2);
  });

  test('ignores a second login while loading', () async {
    final gate = <int>[0];
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {
      gate[0]++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return const Success(AuthSession(token: 'tk'));
    });

    final first = vm.login(email: 'a@b.com', password: 'passw0rd');
    final second = vm.login(email: 'a@b.com', password: 'passw0rd');
    await Future.wait([first, second]);

    expect(gate[0], 1);
  });
}
