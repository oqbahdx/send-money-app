import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../constants/app_colors.dart';

class AppToast {
  AppToast._();

  static Future<void> showError(String message) {
    return _show(
      message: message,
      backgroundColor: AppColors.error,
      textColor: Colors.white,
    );
  }

  static Future<void> showSuccess(String message) {
    return _show(
      message: message,
      backgroundColor: AppColors.success,
      textColor: Colors.white,
    );
  }

  static Future<void> showInfo(String message) {
    return _show(
      message: message,
      backgroundColor: AppColors.textPrimary,
      textColor: Colors.white,
    );
  }

  static Future<void> _show({
    required String message,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: 14,
    );
  }
}
