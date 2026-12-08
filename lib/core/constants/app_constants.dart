/// ثوابت التطبيق
class AppConstants {
  static const String appName = 'مدير أموالي';

  // إصدار قاعدة البيانات الحقيقي في DatabaseHelper هو 3
  // (1: الجداول الأساسية، 2: جدول الميزانيات، 3: حساب وجهة التحويل).
  // ملف قاعدة البيانات الفعلي هو money_manager_<profileId>.db لكل شخص.
  static const int dbVersion = 3;

  // تبويبات العرض المطلوبة: يومي / أسبوعي / شهري / إجمالي
  static const List<String> periodTabs = ['يومي', 'أسبوعي', 'شهري', 'إجمالي'];
}
