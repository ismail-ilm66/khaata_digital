import 'package:flutter/material.dart';
import '../feedback/haptics.dart';

/// Snackbar helpers. Use the [ScaffoldMessengerState] versions after an
/// `await` (capture `ScaffoldMessenger.of(context)` first).
extension Feedback on ScaffoldMessengerState {
  /// Brief confirmation ("Saved"). Replaces any snackbar on screen.
  void toast(String message) {
    hideCurrentSnackBar();
    showSnackBar(SnackBar(content: Text(message)));
  }

  /// A snackbar with an Undo action, for reversible destructive actions.
  void undo({
    required String message,
    required String undoLabel,
    required VoidCallback onUndo,
  }) {
    Haptics.warning(); // something was just removed
    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: undoLabel,
          onPressed: () {
            Haptics.selection();
            onUndo();
          },
        ),
      ),
    );
  }
}

/// A note with one action ("The team replied · Open").
extension ActionToast on ScaffoldMessengerState {
  void toastWithAction({
    required String message,
    required String label,
    required VoidCallback onPressed,
  }) {
    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        // An action alone would keep it up until tapped.
        persist: false,
        action: SnackBarAction(label: label, onPressed: onPressed),
      ),
    );
  }
}

void showToast(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).toast(message);

void showUndo(
  BuildContext context, {
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) => ScaffoldMessenger.of(
  context,
).undo(message: message, undoLabel: undoLabel, onUndo: onUndo);
