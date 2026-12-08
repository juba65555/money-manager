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
    // لا نحدد fontFamily هنا: خط Cairo غير مضمّن في pubspec،
    // فكان الاسم بلا أثر ويُربك من يقرأ الكود. الخط الافتراضي يعرض العربية سليماً.
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
    ),
  );
}
