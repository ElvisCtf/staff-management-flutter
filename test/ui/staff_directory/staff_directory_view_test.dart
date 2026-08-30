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
  _FakeRepo(this.pages);
  final Map<int, StaffPage> pages;
  final requested = <int>[];

  @override
  Future<Result<StaffPage>> fetchPage(int page) async {
    requested.add(page);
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
      MaterialApp(home: StaffDirectoryView(viewModel: vm, onLogout: () {})),
    );
    await tester.pump(); // kick off initial load
    await tester.pumpAndSettle(); // settle to ready
    return vm;
  }

  testWidgets('renders app bar, masked token and staff rows', (tester) async {
    await pump(tester, _FakeRepo({1: _page(1, [_m(1), _m(2)], 1)}));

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
    await pump(tester, _FakeRepo({1: _page(1, [_m(1)], 1)}));

    await tester.tap(find.byTooltip('Show token'));
    await tester.pump();
    expect(find.text('SECRET123'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide token'));
    await tester.pump();
    expect(find.text('SECRET123'), findsNothing);
  });

  testWidgets('loadMore appends second page below the first', (tester) async {
    final repo = _FakeRepo({
      1: _page(1, [_m(1)], 2),
      2: _page(2, [_m(2)], 2),
    });
    final model = await pump(tester, repo);
    expect(find.text('u1@reqres.in'), findsOneWidget);

    await model.loadMore();
    await tester.pumpAndSettle();

    expect(repo.requested, contains(2));
    expect(find.text('u1@reqres.in'), findsOneWidget); // still present
    expect(find.text('u2@reqres.in'), findsOneWidget); // appended
  });

  testWidgets('no load-more UI on last page', (tester) async {
    await pump(tester, _FakeRepo({1: _page(1, [_m(1)], 1)}));
    expect(find.text('Load more…'), findsNothing);
  });

  testWidgets('empty result shows empty state', (tester) async {
    await pump(tester, _FakeRepo({
      1: const StaffPage(items: [], page: 1, perPage: 0, total: 0, totalPages: 0),
    }));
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
      repository: _FakeRepo({1: _page(1, [_m(1)], 1)}),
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
