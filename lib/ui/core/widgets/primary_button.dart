import 'package:flutter/material.dart';

/// Reusable full-width button with a built-in loading state.
///
/// When [isLoading] is true the child is replaced by a spinner and the button
/// is disabled — matching the login "Logging in..." requirement.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
  });

  final String label;
  final String? loadingLabel;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    loadingLabel ?? label,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Text(label),
    );
  }
}
