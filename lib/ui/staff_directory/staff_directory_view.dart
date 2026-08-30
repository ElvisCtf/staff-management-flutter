import 'package:flutter/material.dart';

import '../../domain/models/staff.dart';
import '../core/app_theme.dart';
import '../core/widgets/remote_avatar.dart';
import 'staff_directory_state.dart';
import 'staff_directory_view_model.dart';

/// Lean Staff Directory view: token header (maskable) + infinite-scroll list.
class StaffDirectoryView extends StatefulWidget {
  const StaffDirectoryView({
    super.key,
    required this.viewModel,
    required this.onLogout,
  });

  final StaffDirectoryViewModel viewModel;
  final VoidCallback onLogout;

  @override
  State<StaffDirectoryView> createState() => _StaffDirectoryViewState();
}

class _StaffDirectoryViewState extends State<StaffDirectoryView> {
  final _scrollController = ScrollController();

  static const double _loadMoreOffset = 300;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    widget.viewModel.addListener(_onViewModelChanged);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (widget.viewModel.state.status == StaffListStatus.ready) {
      _scheduleAutoFill();
    }
  }

  void _onScroll() => _scheduleAutoFill();

  /// Loads the next page automatically once the bottom (within
  /// [_loadMoreOffset]) is within reach — including the case where the loaded
  /// pages do not even fill the viewport, so no manual interaction is needed.
  void _scheduleAutoFill() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = widget.viewModel.state;
      // A failed append requires an explicit Retry, never an auto-loop.
      if (!state.hasMore || state.isLoadingMore || state.loadMoreFailure != null) {
        return;
      }
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.maxScrollExtent - position.pixels <= _loadMoreOffset) {
        widget.viewModel.loadMore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Log out',
            onPressed: widget.onLogout,
          ),
          title: const Text('Staff List'),
        ),
        body: SafeArea(
          top: false,
          child: _buildBody(context),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final state = widget.viewModel.state;

    return switch (state.status) {
      StaffListStatus.idle || StaffListStatus.loading =>
        const Center(child: CircularProgressIndicator()),
      StaffListStatus.failure => _InitialError(
          message: state.initialFailure?.message ?? 'Server Error',
          onRetry: widget.viewModel.load,
        ),
      StaffListStatus.ready => Column(
          children: [
            _TokenBar(
              token: widget.viewModel.token,
              visible: state.tokenVisible,
              onToggle: widget.viewModel.toggleTokenVisibility,
            ),
            Expanded(
              child: state.members.isEmpty
                  ? const Center(child: Text('No staff found'))
                  : ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.gutter,
                        vertical: 8,
                      ),
                      itemCount: state.members.length +
                          (state.hasMore ||
                                  state.isLoadingMore ||
                                  state.loadMoreFailure != null
                              ? 1
                              : 0),
                      itemBuilder: (context, index) {
                        if (index < state.members.length) {
                          return _StaffTile(member: state.members[index]);
                        }
                        return _ListFooter(
                          state: state,
                          onLoadMore: widget.viewModel.loadMore,
                        );
                      },
                      separatorBuilder: (_, _) => const Divider(height: 1),
                    ),
            ),
          ],
        ),
    };
  }
}

/// Row with the session token, masked by default with a reveal toggle.
class _TokenBar extends StatelessWidget {
  const _TokenBar({
    required this.token,
    required this.visible,
    required this.onToggle,
  });

  final String token;
  final bool visible;
  final VoidCallback onToggle;

  static const String _masked = '••••••••••••';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 12, 8, 12),
      child: Row(
        children: [
          Text(
            'Token:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                token.isEmpty ? '—' : (visible ? token : _masked),
                key: const ValueKey('token-value'),
                style: TextStyle(
                  fontFamily: 'monospace',
                  letterSpacing: visible ? 1 : 2,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(visible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined),
            tooltip: visible ? 'Hide token' : 'Show token',
            onPressed: token.isEmpty ? null : onToggle,
          ),
        ],
      ),
    );
  }
}

/// One staff row: avatar, name, email. Text truncates instead of overflowing.
class _StaffTile extends StatelessWidget {
  const _StaffTile({required this.member});

  final StaffMember member;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          RemoteAvatar(url: member.avatarUrl),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName.trim().isEmpty ? 'Unknown' : member.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  member.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Footer row at the bottom of the list.
///
/// - fetching next page: spinner ("Loading…"),
/// - failed append: message + Retry,
/// - more pages pending (rare idle frame before auto-load kicks in):
///   passive "Load more" indicator,
/// - last page reached: nothing.
class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onLoadMore});

  final StaffDirectoryState state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Loading…'),
            ],
          ),
        ),
      );
    }

    if (state.loadMoreFailure != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.loadMoreErrorMessage ?? 'Server Error'),
            TextButton(onPressed: onLoadMore, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (state.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.expand_more, size: 20),
              SizedBox(width: 6),
              Text('Load more'),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Full-screen state when page 1 fails: message + retry.
class _InitialError extends StatelessWidget {
  const _InitialError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
