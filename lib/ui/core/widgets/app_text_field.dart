import 'package:flutter/material.dart';

/// Text field styled per the app theme.
///
/// For password fields pass [isPassword]; the field then renders a
/// visibility toggle whose state is owned by the parent via
/// [obscureText] + [onToggleVisibility].
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.isPassword = false,
    this.onToggleVisibility,
    this.onSubmitted,
    this.errorText,
    this.validator,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool isPassword;
  final VoidCallback? onToggleVisibility;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        errorText: errorText,
        suffixIcon: isPassword
            ? IconButton(
                // Action-based convention (matches the token toggle):
                // plain eye = masked, tap to reveal; slashed eye = shown.
                icon: Icon(
                  obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onToggleVisibility,
                tooltip: obscureText ? 'Show password' : 'Hide password',
              )
            : null,
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
