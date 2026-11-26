import 'package:cartify/app/app_colors.dart';
import 'package:cartify/providers/cart_provider.dart';
import 'package:cartify/ui/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';

void showCartifySnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.primaryDark,
        duration: const Duration(seconds: 2),
      ),
    );
}

Future<void> handleActionFeedback(
  BuildContext context,
  ActionFeedback feedback,
) async {
  if (!context.mounted) return;
  showCartifySnackBar(
    context,
    feedback.message,
    isError: !feedback.isSuccess,
  );
  if (feedback.requiresAuth) {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }
}
