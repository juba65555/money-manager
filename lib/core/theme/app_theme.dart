import 'package:flutter/material.dart';

/// ثيمات التطبيق: نهاري وليلي
/// الألوان: أخضر للدخل، أحمر للمصروف، أزرق للرصيد
class AppTheme {
  static const Color incomeGreen = Color(0xFF2E9E5B);
  static const Color expenseRed = Color(0xFFD64545);
  static const Color primaryBlue = Color(0xFF2563EB);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
    ),
    fontFamily: 'Cairo', // يضاف ملف الخط لاحقاً في pubspec إن أردت خطاً عربياً مخصصاً
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
    ),
    fontFamily: 'Cairo',
  );
}
