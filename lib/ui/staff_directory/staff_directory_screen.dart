import 'package:flutter/material.dart';

import '../../core/session/session_store.dart';
import '../../data/repositories/staff_repository.dart';
import '../router/app_router.dart';
import 'staff_directory_view.dart';
import 'staff_directory_view_model.dart';

/// Composition root for the Staff Directory feature.
class StaffDirectoryScreen extends StatefulWidget {
  const StaffDirectoryScreen({
    super.key,
    required this.staffRepository,
    required this.sessionStore,
  });

  final StaffRepository staffRepository;
  final SessionStore sessionStore;

  @override
  State<StaffDirectoryScreen> createState() => _StaffDirectoryScreenState();
}

class _StaffDirectoryScreenState extends State<StaffDirectoryScreen> {
  late final StaffDirectoryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = StaffDirectoryViewModel(
      repository: widget.staffRepository,
      sessionStore: widget.sessionStore,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _onLogout() {
    widget.sessionStore.clear();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRouter.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return StaffDirectoryView(viewModel: _viewModel, onLogout: _onLogout);
  }
}
