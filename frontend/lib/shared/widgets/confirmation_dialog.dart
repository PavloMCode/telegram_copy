import 'gradient_surfaces.dart';
import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

Future<bool> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = true,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => GradientAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              confirmLabel,
              style: destructive
                  ? TextStyle(color: AppTheme.colorsOf(dialogContext).error)
                  : null,
            ),
          ),
        ],
      ),
    ) ??
    false;
