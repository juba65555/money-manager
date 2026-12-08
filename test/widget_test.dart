// اختبار وحدة لقائمة العملات (بدون تشغيل واجهة كاملة)
import 'package:flutter_test/flutter_test.dart';
import 'package:money_manager/data/models/currency.dart';

void main() {
  test('قائمة العملات تحتوي على 130 عملة على الأقل', () {
    expect(AppCurrency.all.length, greaterThanOrEqualTo(130));
  });

  test('البحث برمز معروف يرجع العملة الصحيحة', () {
    expect(AppCurrency.byCode('EGP').name, 'جنيه مصري');
    expect(AppCurrency.byCode('USD').symbol, r'$');
  });

  test('رمز غير معروف يرجع العملة الافتراضية (الأولى)', () {
    expect(AppCurrency.byCode('XXX').code, 'EGP');
  });

  test('كل عملة لها رمز واسم ورمز مختصر غير فارغ', () {
    for (final c in AppCurrency.all) {
      expect(c.code.isNotEmpty, true);
      expect(c.name.isNotEmpty, true);
      expect(c.symbol.isNotEmpty, true);
    }
  });
}
