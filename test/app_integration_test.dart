import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:staff_management_flutter/core/di/injector.dart';
import 'package:staff_management_flutter/main.dart';

/// Full-app integration test wired through get_it with a fake HTTP backend —
/// proves the entry point boots, routes Login -> Staff Directory, and paginates.
void main() {
  late MockClient client;
  final loginCalls = <String>[];
  final usersCalls = <int>[];

  setUp(() async {
    await sl.reset();
    loginCalls.clear();
    usersCalls.clear();

    client = MockClient((request) async {
      switch (request.url.path) {
        case '/api/login':
          loginCalls.add(request.url.query);
          return http.Response(
            jsonEncode({'token': 'QpwL5tke4Pnpja7X4'}),
            200,
            headers: const {'content-type': 'application/json'},
          );
        case '/api/users':
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          usersCalls.add(page);
          return http.Response(
            jsonEncode({
              'page': page,
              'per_page': 2,
              'total': 4,
              'total_pages': 2,
              'data': [
                for (var i = 0; i < 2; i++)
                  {
                    'id': (page - 1) * 2 + i + 1,
                    'email': 'u${(page - 1) * 2 + i + 1}@reqres.in',
                    'first_name': 'F${page}i',
                    'last_name': 'L${page}i',
                    'avatar': 'https://reqres.in/img/faces/x.jpg',
                  },
              ],
            }),
            200,
            headers: const {'content-type': 'application/json'},
          );
        default:
          return http.Response('not found', 404);
      }
    });

    configureCoreDependencies(httpClient: client);
    configureAuthDependencies();
    configureStaffDependencies();
  });

  tearDown(() async => sl.reset());

  Future<void> login(WidgetTester tester) async {
    await tester.pumpWidget(const StaffManagementApp());
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'eve.holt@reqres.in');
    await tester.enterText(fields.at(1), 'cityslicka');
    await tester.tap(find.text('Log In'));
    await tester.pump(); // loading
    await tester.pumpAndSettle(); // resolve + navigate
  }

  testWidgets('boots to Login screen', (tester) async {
    await tester.pumpWidget(const StaffManagementApp());
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('login routes to Staff Directory with data + token masked', (
    tester,
  ) async {
    await login(tester);

    expect(loginCalls, hasLength(1));
    expect(loginCalls.first, contains('delay=5'));
    expect(find.text('Staff List'), findsOneWidget);
    expect(find.text('QpwL5tke4Pnpja7X4'), findsNothing); // masked
    expect(find.text('u1@reqres.in'), findsOneWidget); // page 1
  });

  testWidgets('short first page auto-loads page 2 without scrolling', (
    tester,
  ) async {
    await login(tester);
    await tester.pumpAndSettle();

    expect(usersCalls, containsAllInOrder([1, 2]));
    expect(find.text('u3@reqres.in'), findsOneWidget); // from page 2
    expect(find.text('Load more'), findsNothing); // reached last page
  });

  testWidgets('revealing token then logging out returns to Login', (
    tester,
  ) async {
    await login(tester);

    await tester.tap(find.byTooltip('Show token'));
    await tester.pump();
    expect(find.text('QpwL5tke4Pnpja7X4'), findsOneWidget);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('login server error shows retryable banner', (tester) async {
    // Override with a failing login.
    await sl.reset();
    configureCoreDependencies(
      httpClient: MockClient((_) async => http.Response('{}', 500)),
    );
    configureAuthDependencies();
    configureStaffDependencies();

    await tester.pumpWidget(const StaffManagementApp());
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'a@b.com');
    await tester.enterText(fields.at(1), 'cityslicka');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Server Error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
