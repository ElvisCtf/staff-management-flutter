import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../router/app_router.dart';
import 'login_view.dart';
import 'login_view_model.dart';

/// Composition root for the Login feature: builds the ViewModel, wires the
/// repository, and handles post-auth navigation.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LoginViewModel(authRepository: widget.authRepository);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _onLoggedIn() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRouter.staffDirectory);
  }

  @override
  Widget build(BuildContext context) {
    return LoginView(viewModel: _viewModel, onLoggedIn: _onLoggedIn);
  }
}
