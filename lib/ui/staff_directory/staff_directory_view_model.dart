import 'package:flutter/foundation.dart';

import '../../core/session/session_store.dart';
import '../../data/repositories/staff_repository.dart';
import 'staff_directory_state.dart';

/// Presentation + pagination logic for the Staff Directory screen.
class StaffDirectoryViewModel extends ChangeNotifier {
  StaffDirectoryViewModel({
    required this.repository,
    required this.sessionStore,
  });

  final StaffRepository repository;
  final SessionStore sessionStore;

  StaffDirectoryState _state = const StaffDirectoryState();
  StaffDirectoryState get state => _state;

  /// Session token from the in-memory store (empty if somehow absent — the
  /// screen still renders, showing "no token").
  String get token => sessionStore.current?.token ?? '';

  /// Loads page 1. Safe to re-call for retry after an initial failure.
  Future<void> load() async {
    if (_state.status == StaffListStatus.loading) return;
    _state = _state.copyWith(
      status: StaffListStatus.loading,
      clearInitialFailure: true,
    );
    notifyListeners();

    final result = await repository.fetchPage(1);
    _state = result.when(
      onSuccess: (page) => _state.copyWith(
        status: StaffListStatus.ready,
        members: page.items,
        currentPage: page.page,
        hasMore: page.hasMore,
        clearLoadMoreFailure: true,
      ),
      onFailure: (failure) => _state.copyWith(
        status: StaffListStatus.failure,
        initialFailure: failure,
      ),
    );
    notifyListeners();
  }

  /// Appends the next page to the existing list (no full reload).
  ///
  /// No-ops unless idle-with-more: guards against duplicate scroll events and
  /// requests past the last page.
  Future<void> loadMore() async {
    if (_state.isLoadingMore || !_state.hasMore) return;
    if (_state.status != StaffListStatus.ready) return;

    _state = _state.copyWith(isLoadingMore: true, clearLoadMoreFailure: true);
    notifyListeners();

    final result = await repository.fetchPage(_state.currentPage + 1);
    _state = result.when(
      onSuccess: (page) => _state.copyWith(
        members: [..._state.members, ...page.items],
        currentPage: page.page,
        hasMore: page.hasMore,
        isLoadingMore: false,
        clearLoadMoreFailure: true,
      ),
      // Keep already-loaded pages; surface a retriable footer error.
      onFailure: (failure) => _state.copyWith(
        isLoadingMore: false,
        loadMoreFailure: failure,
      ),
    );
    notifyListeners();
  }

  void toggleTokenVisibility() {
    _state = _state.copyWith(tokenVisible: !_state.tokenVisible);
    notifyListeners();
  }
}
