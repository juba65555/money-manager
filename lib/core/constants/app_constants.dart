/// ثوابت التطبيق
class AppConstants {
  static const String appName = 'مدير أموالي';
  static const String currency = 'ج.م'; // غيّر العملة من الإعدادات لاحقاً
  static const String dbName = 'money_manager.db';
  static const int dbVersion = 1;

  // تبويبات العرض المطلوبة: يومي / أسبوعي / شهري / إجمالي
  static const List<String> periodTabs = ['يومي', 'أسبوعي', 'شهري', 'إجمالي'];
}
