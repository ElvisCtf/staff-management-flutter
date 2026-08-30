import '../../core/result/failure.dart';
import '../../domain/models/staff.dart';

enum StaffListStatus { idle, loading, ready, failure }

/// Immutable snapshot of the Staff Directory screen.
///
/// [members] grows by whole appended pages: the list identity changes but the
/// preceding items keep their widget state (ListView.builder only builds
/// visible rows, so nothing is "re-rendered" wholesale).
class StaffDirectoryState {
  const StaffDirectoryState({
    this.status = StaffListStatus.idle,
    this.members = const [],
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.initialFailure,
    this.tokenVisible = false,
  });

  final StaffListStatus status;
  final List<StaffMember> members;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;

  /// Transient error while appending a page (kept visible above the footer).
  final Failure? loadMoreFailure;

  /// Fatal error: the very first page could not be loaded.
  final Failure? initialFailure;

  final bool tokenVisible;

  bool get hasInitialError =>
      status == StaffListStatus.failure && initialFailure != null;

  String? get loadMoreErrorMessage => loadMoreFailure?.message;

  StaffDirectoryState copyWith({
    StaffListStatus? status,
    List<StaffMember>? members,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
    Failure? initialFailure,
    bool clearInitialFailure = false,
    bool? tokenVisible,
  }) {
    return StaffDirectoryState(
      status: status ?? this.status,
      members: members ?? this.members,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : (loadMoreFailure ?? this.loadMoreFailure),
      initialFailure: clearInitialFailure
          ? null
          : (initialFailure ?? this.initialFailure),
      tokenVisible: tokenVisible ?? this.tokenVisible,
    );
  }
}
