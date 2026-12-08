import 'dart:io';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transaction_model.dart';

/// خدمة التصدير — الخطوة 8 (الأخيرة)
/// CSV يفتح في Excel مباشرة، و Excel حقيقي بصيغة .xlsx
/// الملف يُحفظ في مجلد مؤقت ثم يُشارك للمستخدم (واتساب، إيميل، Drive...)
class ExportService {
  static String _typeLabel(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return 'دخل';
      case TransactionType.expense:
        return 'مصروف';
      case TransactionType.transfer:
        return 'تحويل';
    }
  }

  static String _fileName(String ext) {
    final now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return 'money_manager_$now.$ext';
  }

  static List<List<dynamic>> _rows(List<AppTransaction> transactions) {
    final rows = <List<dynamic>>[
      ['التاريخ', 'الوصف', 'التصنيف', 'الحساب', 'النوع', 'المبلغ'],
    ];
    for (final t in transactions) {
      rows.add([
        DateFormat('yyyy-MM-dd').format(t.date),
        t.title,
        t.category,
        t.account,
        _typeLabel(t.type),
        t.amount,
      ]);
    }
    return rows;
  }

  /// تصدير CSV
  static Future<void> exportCsv(List<AppTransaction> transactions) async {
    final csv = const ListToCsvConverter().convert(_rows(transactions));
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${_fileName('csv')}');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)], text: 'بيانات مدير أموالي');
  }

  /// تصدير Excel (.xlsx)
  static Future<void> exportExcel(List<AppTransaction> transactions) async {
    final excel = Excel.createExcel();
    final sheet = excel['المعاملات'];
    for (final row in _rows(transactions)) {
      sheet.appendRow(row.map((c) => TextCellValue(c.toString())).toList());
    }
    final bytes = excel.encode();
    if (bytes == null) throw Exception('تعذر إنشاء ملف Excel');

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${_fileName('xlsx')}');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(file.path)], text: 'بيانات مدير أموالي');
  }
}
