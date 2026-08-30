import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/core/session/session_store.dart';
import 'package:staff_management_flutter/data/repositories/staff_repository.dart';
import 'package:staff_management_flutter/domain/models/auth_session.dart';
import 'package:staff_management_flutter/domain/models/staff.dart';
import 'package:staff_management_flutter/ui/staff_directory/staff_directory_view.dart';
import 'package:staff_management_flutter/ui/staff_directory/staff_directory_view_model.dart';

class _FakeRepo implements StaffRepository {
  _FakeRepo(this.pages, {this.latency = Duration.zero});
  final Map<int, StaffPage> pages;
  final Duration latency;
  final requested = <int>[];

  @override
  Future<Result<StaffPage>> fetchPage(int page) async {
    requested.add(page);
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final p = pages[page];
    return p == null ? const FailureResult(NetworkFailure()) : Success(p);
  }
}

StaffMember _m(int id) => StaffMember(
  id: id,
  email: 'u$id@reqres.in',
  firstName: 'First$id',
  lastName: 'Last$id',
  avatarUrl: '',
);

StaffPage _page(int n, List<StaffMember> items, int totalPages) => StaffPage(
  items: items,
  page: n,
  perPage: items.length,
  total: totalPages * items.length,
  totalPages: totalPages,
);

void main() {
  late SessionStore store;
  late StaffDirectoryViewModel vm;

  setUp(() {
    store = SessionStore()..save(const AuthSession(token: 'SECRET123'));
  });

  Future<StaffDirectoryViewModel> pump(
    WidgetTester tester,
    StaffRepository repo,
  ) async {
    vm = StaffDirectoryViewModel(repository: repo, sessionStore: store);
    await tester.pumpWidget(
      MaterialApp(
        home: StaffDirectoryView(viewModel: vm, onLogout: () {}),
      ),
    );
    await tester.pump(); // kick off initial load
    await tester.pumpAndSettle(); // settle to ready
    return vm;
  }

  testWidgets('renders app bar, masked token and staff rows', (tester) async {
    await pump(
      tester,
      _FakeRepo({
        1: _page(1, [_m(1), _m(2)], 1),
      }),
    );

    expect(find.text('Staff List'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.text('First1 Last1'), findsOneWidget);
    expect(find.text('u1@reqres.in'), findsOneWidget);
    expect(find.text('u2@reqres.in'), findsOneWidget);
    // Masked by default: real token is not visible anywhere in the tree.
    expect(find.text('SECRET123'), findsNothing);
    expect(find.text('••••••••••••'), findsOneWidget);
  });

  testWidgets('toggle reveals and re-masks the token', (tester) async {
    await pump(
      tester,
      _FakeRepo({
        1: _page(1, [_m(1)], 1),
      }),
    );

    // Masked = plain eye (action = reveal), matching the password toggle.
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Show token'));
    await tester.pump();
    expect(find.text('SECRET123'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(find.byTooltip('Hide token'));
    await tester.pump();
    expect(find.text('SECRET123'), findsNothing);
  });

  testWidgets('Case 1: short list auto-loads next page without interaction', (
    tester,
  ) async {
    final repo = _FakeRepo({
      1: _page(1, [_m(1)], 2),
      2: _page(2, [_m(2)], 2),
    }, latency: const Duration(milliseconds: 50));
    await pump(
      tester,
      repo,
    ); // settles through page 1 AND the auto-fired page 2

    expect(repo.requested, [1, 2]);
    expect(find.text('u1@reqres.in'), findsOneWidget); // kept
    expect(find.text('u2@reqres.in'), findsOneWidget); // appended
    // Last page reached: all footer affordances gone.
    expect(find.text('Load more'), findsNothing);
    expect(find.text('Loading…'), findsNothing);
  });

  testWidgets('Case 2: long list auto-loads on reaching the bottom', (
    tester,
  ) async {
    final repo = _FakeRepo({
      1: _page(1, List.generate(30, _m), 2),
      2: _page(2, [_m(31)], 2),
    });
    await pump(tester, repo);

    // At the top, page 2 must NOT have been fetched yet.
    expect(repo.requested, [1]);
    expect(find.text('u31@reqres.in'), findsNothing);

    await tester.fling(find.byType(ListView), const Offset(0, -4000), 6000);
    await tester.pumpAndSettle();

    expect(repo.requested, contains(2));
    expect(find.text('u31@reqres.in'), findsOneWidget);
  });

  testWidgets('failed append stops auto-loading and offers Retry', (
    tester,
  ) async {
    final repo = _FakeRepo({
      1: _page(1, [_m(1)], 3),
    }); // page 2 -> failure
    await pump(tester, repo);
    await tester.pumpAndSettle();

    expect(
      repo.requested.where((p) => p == 2).length,
      1, // exactly one attempt, no retry loop
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('u1@reqres.in'), findsOneWidget); // prior data kept
  });

  testWidgets('no load-more UI on last page', (tester) async {
    await pump(
      tester,
      _FakeRepo({
        1: _page(1, [_m(1)], 1),
      }),
    );
    expect(find.text('Load more'), findsNothing);
    expect(find.text('Loading…'), findsNothing);
  });

  testWidgets('empty result shows empty state', (tester) async {
    await pump(
      tester,
      _FakeRepo({
        1: const StaffPage(
          items: [],
          page: 1,
          perPage: 0,
          total: 0,
          totalPages: 0,
        ),
      }),
    );
    expect(find.text('No staff found'), findsOneWidget);
  });

  testWidgets('initial failure shows retry screen', (tester) async {
    await pump(tester, _FakeRepo({})); // page 1 not stubbed -> NetworkFailure
    expect(find.text('Server Error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('logout button invokes callback', (tester) async {
    var loggedOut = 0;
    final model = StaffDirectoryViewModel(
      repository: _FakeRepo({
        1: _page(1, [_m(1)], 1),
      }),
      sessionStore: store,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: StaffDirectoryView(viewModel: model, onLogout: () => loggedOut++),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back));
    expect(loggedOut, 1);
  });
}
