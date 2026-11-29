import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Shows a short summary before an import replaces local data. Returns true
/// only when the user confirms, false for cancel or a dismissed dialog.
Future<bool> showImportPreview(BuildContext context, String summary) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final s = dialogContext.str;
      final l10n = MaterialLocalizations.of(dialogContext);
      return AlertDialog(
        title: Text(s.backupImport),
        content: Text(summary),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.okButtonLabel),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
