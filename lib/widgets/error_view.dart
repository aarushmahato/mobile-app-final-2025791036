import 'package:flutter/material.dart';

/// Shows the error and the button that lets the user try again.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.buttonText = 'Retry',
  });

  final String message;
  final VoidCallback onRetry;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: Text(buttonText)),
          ],
        ),
      ),
    );
  }
}
