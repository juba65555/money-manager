import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/currency.dart';

/// مزوّد الإعدادات — العملة
/// العملة المختارة تُحفظ محلياً وتُطبق على كل المبالغ في التطبيق
class SettingsProvider extends ChangeNotifier {
  static const String _currencyKey = 'currency_code';

  String _currencyCode = 'EGP';

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _currencyCode = prefs.getString(_currencyKey) ?? 'EGP';
    notifyListeners();
  }

  AppCurrency get currency => AppCurrency.byCode(_currencyCode);
  String get currencyCode => _currencyCode;
  String get currencySymbol => currency.symbol;

  Future<void> setCurrency(String code) async {
    _currencyCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, code);
  }

  /// تنسيق مبلغ بالعملة المختارة
  String format(double amount) {
    // تنسيق بسيط بدون intl لتفادي تعقيد العملات المختلفة
    final text = amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
    return '$text $currencySymbol';
  }
}
