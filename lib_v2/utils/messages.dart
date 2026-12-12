import 'package:flutter/material.dart';

import 'theme.dart';

// Red SnackBar for invalid input or a failed action.
void showError(BuildContext context, String message) {
  _show(context, message, Colors.red.shade700);
}

// Green SnackBar after a successful save.
void showSuccess(BuildContext context, String message) {
  _show(context, message, Colors.green.shade700);
}

void _show(BuildContext context, String message, Color color) {
  final messenger = ScaffoldMessenger.of(context);
  // Remove the old message first so the new one shows right away.
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(
    // trueColor: red stays red and green stays green in dark mode too.
    SnackBar(content: Text(message), backgroundColor: trueColor(color)),
  );
}
