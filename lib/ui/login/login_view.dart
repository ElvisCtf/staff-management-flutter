import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/error_banner.dart';
import '../core/widgets/primary_button.dart';
import 'login_state.dart';
import 'login_validators.dart';
import 'login_view_model.dart';

/// Lean presentation widget: renders [LoginViewModel] state, owns only the
/// form controllers + validation. Navigation is delegated via [onLoggedIn].
class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    required this.viewModel,
    required this.onLoggedIn,
  });

  final LoginViewModel viewModel;
  final VoidCallback onLoggedIn;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onStateChanged);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (widget.viewModel.state.status == LoginStatus.success) {
      widget.onLoggedIn();
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    widget.viewModel.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final state = widget.viewModel.state;
    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: SafeArea(
        child: Align(
          // Bias the form toward the top third instead of dead-center.
          alignment: const Alignment(0, -0.35),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.gutter,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'LOGIN',
                        textAlign: TextAlign.center,
                        style: AppTheme.title,
                      ),
                      const SizedBox(height: 32),
                      AppTextField(
                        controller: _emailController,
                        hintText: 'Email Address',
                        labelText: 'Email Address',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        // .username is the content type iOS matches saved
                        // password entries against (keyboard stays email).
                        autofillHints: const [
                          AutofillHints.username,
                          AutofillHints.email,
                        ],
                        validator: LoginValidators.email,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        labelText: 'Password',
                        isPassword: true,
                        obscureText: !state.passwordVisible,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onToggleVisibility:
                            widget.viewModel.togglePasswordVisibility,
                        onSubmitted: (_) => _submit(),
                        validator: LoginValidators.password,
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Log In',
                        loadingLabel: 'Logging in...',
                        isLoading: state.isLoading,
                        onPressed: _submit,
                      ),
                      ErrorBanner(
                        message: state.errorMessage,
                        actionLabel: state.errorActionLabel ?? 'OK',
                        onAction: () => state.failure?.isRetryable ?? false
                            ? widget.viewModel.retry()
                            : widget.viewModel.dismissError(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
