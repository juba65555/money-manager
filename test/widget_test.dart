// اختبار وحدة لقائمة العملات ونموذج المعاملة (بدون تشغيل واجهة كاملة)
import 'package:flutter_test/flutter_test.dart';
import 'package:money_manager/data/models/currency.dart';
import 'package:money_manager/data/models/transaction_model.dart';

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

  test('أكواد العملات غير مكررة', () {
    final codes = AppCurrency.all.map((c) => c.code).toList();
    expect(codes.toSet().length, codes.length);
  });

  test('عملة موريتانيا بالكود الحالي MRU وليس الملغى MRO', () {
    expect(AppCurrency.byCode('MRU').name, 'أوقية موريتانية');
    expect(
      AppCurrency.all.any((c) => c.code == 'MRO'),
      false,
    );
  });

  test('عملة كرواتيا الملغاة HRK غير موجودة (تستخدم اليورو منذ 2023)', () {
    expect(AppCurrency.all.any((c) => c.code == 'HRK'), false);
  });

  group('AppTransaction', () {
    test('التحويل يحفظ حساب الوجهة في toMap ويسترجعه في fromMap', () {
      final t = AppTransaction(
        id: '1',
        title: 'تحويل',
        category: 'تحويل',
        account: 'نقدي',
        toAccount: 'بطاقة بنكية',
        amount: 250.5,
        type: TransactionType.transfer,
        date: DateTime(2026, 12, 8),
      );
      expect(t.isTransfer, true);
      expect(t.isIncome, false);
      expect(t.isExpense, false);
      final restored = AppTransaction.fromMap(t.toMap());
      expect(restored.toAccount, 'بطاقة بنكية');
      expect(restored.amount, 250.5);
      expect(restored.type, TransactionType.transfer);
    });

    test('الدخل والمصروف ليس لهما حساب وجهة', () {
      final income = AppTransaction(
        id: '2',
        title: 'راتب',
        category: 'راتب',
        account: 'بطاقة بنكية',
        amount: 1000,
        type: TransactionType.income,
        date: DateTime(2026, 12, 8),
      );
      expect(income.toAccount, isNull);
      expect(AppTransaction.fromMap(income.toMap()).isIncome, true);
    });

    test('نوع معاملة غير معروف في قاعدة البيانات لا يسقط التطبيق', () {
      final map = <String, dynamic>{
        'id': '3',
        'title': 'قديمة',
        'category': 'طعام',
        'account': 'نقدي',
        'to_account': null,
        'amount': 50,
        'type': 'unknown_type',
        'date': DateTime(2026, 12, 1).millisecondsSinceEpoch,
      };
      final restored = AppTransaction.fromMap(map);
      expect(restored.type, TransactionType.expense);
    });

    test('المبلغ العشري لا يضيع عند الحفظ والاسترجاع', () {
      final t = AppTransaction(
        id: '4',
        title: 'تسوق',
        category: 'تسوق',
        account: 'نقدي',
        amount: 10.5,
        type: TransactionType.expense,
        date: DateTime(2026, 12, 8),
      );
      expect(AppTransaction.fromMap(t.toMap()).amount, 10.5);
    });
  });
}
