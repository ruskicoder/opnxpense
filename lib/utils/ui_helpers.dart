import 'package:flutter/material.dart';
import '../views/widgets/banners/snackbar_banner.dart';

enum ToastType {
  success,
  error,
  warning,
  info,
}

class AppUI {
  /// Displays a customized TopBanner toast instead of the default bottom SnackBar
  static void showToast(
    BuildContext context,
    String message, {
    ToastType type = ToastType.info,
    int durationSeconds = 3,
  }) {
    bool isError = type == ToastType.error || type == ToastType.warning;

    TopBanner.show(
      context,
      message,
      isError: isError,
      duration: Duration(seconds: durationSeconds),
    );
  }
}
