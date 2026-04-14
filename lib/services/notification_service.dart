import 'package:flutter/material.dart';

class NotificationService {
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  void showError(String message) {
    _show(message: message, backgroundColor: const Color(0xFFB91C1C));
  }

  void showInfo(String message) {
    _show(message: message, backgroundColor: const Color(0xFF1D4ED8));
  }

  void _show({required String message, required Color backgroundColor}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) {
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
