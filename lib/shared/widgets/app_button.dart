import 'package:flutter/material.dart';

enum ButtonVariant { primary, outline, text }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final bool isEnabled;

  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.isEnabled = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final style = switch (variant) {
      ButtonVariant.primary => ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
      ButtonVariant.outline => OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
      ButtonVariant.text => TextButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
    };

    final button = switch (variant) {
      ButtonVariant.primary => ElevatedButton(
        onPressed: (isLoading || !isEnabled) ? null : onPressed,
        style: style,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
      ButtonVariant.outline => OutlinedButton(
        onPressed: (isLoading || !isEnabled) ? null : onPressed,
        style: style,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
      ButtonVariant.text => TextButton(
        onPressed: (isLoading || !isEnabled) ? null : onPressed,
        style: style,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    };

    return button;
  }
}
