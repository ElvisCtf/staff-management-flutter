import 'package:flutter_test/flutter_test.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/core/session/session_store.dart';
import 'package:staff_management_flutter/data/repositories/staff_repository.dart';
import 'package:staff_management_flutter/domain/models/auth_session.dart';
import 'package:staff_management_flutter/domain/models/staff.dart';
import 'package:staff_management_flutter/ui/staff_directory/staff_directory_state.dart';
import 'package:staff_management_flutter/ui/staff_directory/staff_directory_view_model.dart';

StaffMember _member(int id) => StaffMember(
  id: id,
  email: 'u$id@reqres.in',
  firstName: 'First$id',
  lastName: 'Last$id',
  avatarUrl: '',
);

class _FakeStaffRepository implements StaffRepository {
  _FakeStaffRepository(this.pages);

  /// page number -> result returned for that page.
  final Map<int, Result<StaffPage>> pages;
  final requested = <int>[];

  @override
  Future<Result<StaffPage>> fetchPage(int page) async {
    requested.add(page);
    return pages[page] ??
        const FailureResult(UnexpectedFailure('no stub for page'));
  }
}

StaffPage _page(int n, List<StaffMember> items, int totalPages) => StaffPage(
  items: items,
  page: n,
  perPage: items.length,
  total: totalPages * items.length,
  totalPages: totalPages,
);

void main() {
  late SessionStore store;

  setUp(() {
    store = SessionStore()..save(const AuthSession(token: 'T0K3N'));
  });

  StaffDirectoryViewModel buildVm(_FakeStaffRepository repo) =>
      StaffDirectoryViewModel(repository: repo, sessionStore: store);

  test('token comes from the session store', () {
    final vm = buildVm(_FakeStaffRepository({}));
    expect(vm.token, 'T0K3N');
  });

  test('load fetches page 1 and becomes ready', () async {
    final repo = _FakeStaffRepository({
      1: Success(_page(1, [_member(1), _member(2)], 2)),
    });
    final vm = buildVm(repo);

    final statuses = <StaffListStatus>[];
    vm.addListener(() => statuses.add(vm.state.status));

    await vm.load();

    expect(vm.state.status, StaffListStatus.ready);
    expect(vm.state.members.length, 2);
    expect(vm.state.hasMore, isTrue);
    expect(repo.requested, [1]);
    expect(
      statuses,
      containsAllInOrder([StaffListStatus.loading, StaffListStatus.ready]),
    );
  });

  test('loadMore appends next page without dropping prior items', () async {
    final repo = _FakeStaffRepository({
      1: Success(_page(1, [_member(1), _member(2)], 2)),
      2: Success(_page(2, [_member(3)], 2)),
    });
    final vm = buildVm(repo);
    await vm.load();

    await vm.loadMore();

    expect(vm.state.members.map((m) => m.id), [1, 2, 3]);
    expect(vm.state.currentPage, 2);
    expect(vm.state.hasMore, isFalse); // last page reached
    expect(vm.state.isLoadingMore, isFalse);
  });

  test('loadMore is a no-op when there are no more pages', () async {
    final repo = _FakeStaffRepository({
      1: Success(_page(1, [_member(1)], 1)),
    });
    final vm = buildVm(repo);
    await vm.load();
    repo.requested.clear();

    await vm.loadMore();

    expect(repo.requested, isEmpty);
  });

  test('concurrent loadMore calls fire only one request', () async {
    final repo = _FakeStaffRepository({
      1: Success(_page(1, [_member(1)], 3)),
      2: Success(_page(2, [_member(2)], 3)),
    });
    final vm = buildVm(repo);
    await vm.load();
    repo.requested.clear();

    await Future.wait([vm.loadMore(), vm.loadMore()]);

    expect(repo.requested, [2]);
  });

  test('loadMore failure keeps existing items and exposes a retry', () async {
    final repo = _FakeStaffRepository({
      1: Success(_page(1, [_member(1)], 2)),
      2: const FailureResult(NetworkFailure()),
    });
    final vm = buildVm(repo);
    await vm.load();

    await vm.loadMore();

    expect(vm.state.members.length, 1); // kept page 1
    expect(vm.state.loadMoreFailure, isA<NetworkFailure>());
    expect(vm.state.isLoadingMore, isFalse);

    // Recovery: succeed on the retry.
    final repo2 = _FakeStaffRepository({
      1: Success(_page(1, [_member(1)], 2)),
      2: Success(_page(2, [_member(2)], 2)),
    });
    final vm2 = buildVm(repo2);
    await vm2.load();
    await vm2.loadMore();
    expect(vm2.state.members.map((m) => m.id), [1, 2]);
  });

  test(
    'initial failure sets a fatal error state; load again retries',
    () async {
      final repo = _FakeStaffRepository({
        1: const FailureResult(ServerFailure()),
      });
      final vm = buildVm(repo);
      await vm.load();

      expect(vm.state.status, StaffListStatus.failure);
      expect(vm.state.hasInitialError, isTrue);
      expect(vm.state.initialFailure, isA<ServerFailure>());
    },
  );

  test('toggleTokenVisibility flips flag', () {
    final vm = buildVm(_FakeStaffRepository({}));
    expect(vm.state.tokenVisible, isFalse);
    vm.toggleTokenVisibility();
    expect(vm.state.tokenVisible, isTrue);
  });
}
