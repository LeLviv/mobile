import 'package:flutter/material.dart';

import 'app_message.dart';

class AppToast {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    showAppMessage(
      context,
      message,
      variant: isError
          ? AppMessageVariant.errorThreePaws
          : AppMessageVariant.standard,
    );
  }
}
