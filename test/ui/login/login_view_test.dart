import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/data/repositories/auth_repository.dart';
import 'package:staff_management_flutter/domain/models/auth_session.dart';
import 'package:staff_management_flutter/ui/login/login_view.dart';
import 'package:staff_management_flutter/ui/login/login_view_model.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

/// Reads the `obscureText` flag of the last (password) `EditableText`.
bool _passwordObscured(WidgetTester tester) =>
    tester.widgetList<EditableText>(find.byType(EditableText)).last.obscureText;

Finder _field(int index) => find.byType(TextFormField).at(index);

void main() {
  late _MockAuthRepository repo;
  late LoginViewModel vm;
  late int loggedIn;

  setUp(() {
    repo = _MockAuthRepository();
    vm = LoginViewModel(authRepository: repo);
    loggedIn = 0;
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginView(viewModel: vm, onLoggedIn: () => loggedIn++),
      ),
    );
  }

  void stubLogin(Result<AuthSession> result, {Duration delay = Duration.zero}) {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      return result;
    });
  }

  Future<void> fillValidAndSubmit(WidgetTester tester) async {
    await tester.enterText(_field(0), 'eve.holt@reqres.in');
    await tester.enterText(_field(1), 'cityslicka');
    await tester.tap(find.text('Log In'));
  }

  testWidgets('renders LOGIN title and both fields', (tester) async {
    await pump(tester);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Email Address'), findsWidgets);
    expect(_passwordObscured(tester), isTrue);
  });

  testWidgets('invalid input shows field errors and does not call repository', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(_field(0), 'nope');
    await tester.enterText(_field(1), '123');
    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Use only letters and numbers, 6–10 characters'),
      findsOneWidget,
    );
    verifyNever(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('shows loading state then calls onLoggedIn on success', (
    tester,
  ) async {
    stubLogin(
      const Success(AuthSession(token: 't')),
      delay: const Duration(milliseconds: 100),
    );
    await pump(tester);
    await fillValidAndSubmit(tester);
    await tester.pump();

    expect(find.text('Logging in...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(loggedIn, 1);
  });

  testWidgets('shows error banner on auth failure with OK action', (
    tester,
  ) async {
    stubLogin(const FailureResult(AuthFailure()));
    await pump(tester);
    await fillValidAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('shows Retry action on server failure and retrying clears it', (
    tester,
  ) async {
    stubLogin(const FailureResult(ServerFailure()));
    await pump(tester);
    await fillValidAndSubmit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Server Error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    stubLogin(const Success(AuthSession(token: 't')));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(loggedIn, 1);
  });

  testWidgets('tapping password visibility toggle unmasks field', (
    tester,
  ) async {
    await pump(tester);
    expect(_passwordObscured(tester), isTrue);
    // Masked uses the plain eye (action = reveal), same as the token toggle.
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(_passwordObscured(tester), isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });
}
