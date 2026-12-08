import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/currency.dart';

/// مزوّد الإعدادات — العملة والوضع الليلي
/// العملة المختارة تُحفظ محلياً وتُطبق على كل المبالغ في التطبيق
class SettingsProvider extends ChangeNotifier {
  static const String _currencyKey = 'currency_code';
  static const String _themeKey = 'theme_mode';

  String _currencyCode = 'EGP';
  ThemeMode _themeMode = ThemeMode.system;

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currencyCode = prefs.getString(_currencyKey) ?? 'EGP';
      _themeMode = _themeModeFromString(prefs.getString(_themeKey));
    } catch (_) {
      // تعذّر قراءة الإعدادات المحفوظة: نبقى على الافتراضيات
    }
    notifyListeners();
  }

  AppCurrency get currency => AppCurrency.byCode(_currencyCode);
  String get currencyCode => _currencyCode;
  String get currencySymbol => currency.symbol;

  ThemeMode get themeMode => _themeMode;

  static ThemeMode _themeModeFromString(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, _themeModeToString(mode));
  }

  Future<void> setCurrency(String code) async {
    _currencyCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, code);
  }

  /// تنسيق مبلغ بالعملة المختارة — أرقام عربية مثل باقي الشاشات
  /// (قبل الإصلاح كان يستخدم أرقاماً لاتينية مختلفة عن باقي التطبيق)
  String format(double amount) {
    final f = NumberFormat('#,##0.##', 'ar');
    return '${f.format(amount)} $currencySymbol';
  }
}
