import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract class AppColors {
  static const Color background = Colors.white;
  static const Color surface = Colors.white;
  static const Color surfaceElevated = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE5E7EB);

  static const Color accent = Color(0xFF0F766E);
  static const Color accentBlue = Color(0xFF2563EB);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF374151);
  static const Color textMuted = Color(0xFF6B7280);

  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
}

InputDecoration swiftInputDecoration({
  required String label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    labelStyle: TextStyle(
      color: AppColors.textMuted,
      fontFamily: 'DMSans',
      fontSize: 14.sp,
    ),
    hintStyle: TextStyle(
      color: AppColors.textMuted,
      fontFamily: 'DMSans',
      fontSize: 14.sp,
    ),
    floatingLabelStyle: TextStyle(
      color: AppColors.accent,
      fontFamily: 'DMSans',
      fontSize: 13.sp,
    ),
    filled: true,
    fillColor: AppColors.surfaceElevated,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.border, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.accent, width: 1.2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.error, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.error, width: 1.2),
    ),
    errorStyle: TextStyle(
      color: AppColors.error,
      fontFamily: 'DMSans',
      fontSize: 12.sp,
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
  );
}
