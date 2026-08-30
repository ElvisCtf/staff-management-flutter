import 'package:flutter/material.dart';

/// Circular remote image with graceful fallbacks: empty URL, broken link, or
/// offline all render a neutral person icon — an image can never crash a row.
class RemoteAvatar extends StatelessWidget {
  const RemoteAvatar({super.key, required this.url, this.size = 48});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox.fromSize(
        size: Size.square(size),
        child: url.isEmpty
            ? _placeholder(context)
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: size,
                height: size,
                // Any load error falls back to the placeholder: no red screen.
                errorBuilder: (context, _, _) => _placeholder(context),
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : _placeholder(context),
              ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.person_outline,
            size: size * 0.55,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
}
