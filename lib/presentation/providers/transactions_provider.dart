import 'package:flutter/material.dart';

import '../../data/database/database_helper.dart';
import '../../data/models/transaction_model.dart';

/// مزوّد المعاملات — الخطوة 3
/// الآن يقرأ ويحفظ من SQLite عبر DatabaseHelper.
/// البيانات تبقى بعد إغلاق التطبيق (Offline-First).
class TransactionsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // 0 = يومي، 1 = أسبوعي، 2 = شهري، 3 = إجمالي
  int selectedPeriod = 2;

  void setPeriod(int index) {
    selectedPeriod = index;
    notifyListeners();
  }

  List<AppTransaction> _transactions = [];
  bool isLoading = true;

  TransactionsProvider() {
    loadTransactions();
  }

  /// تحميل كل المعاملات من قاعدة البيانات عند بدء التطبيق
  Future<void> loadTransactions() async {
    isLoading = true;
    notifyListeners();
    _transactions = await _db.getAllTransactions();
    isLoading = false;
    notifyListeners();
  }

  List<AppTransaction> get transactions => List.unmodifiable(_transactions);

  // ================= الفلترة حسب الفترة — الخطوة 5 =================
  // 0 يومي: معاملات اليوم فقط
  // 1 أسبوعي: معاملات آخر 7 أيام
  // 2 شهري: معاملات الشهر الحالي
  // 3 إجمالي: كل المعاملات
  List<AppTransaction> get filteredTransactions {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (selectedPeriod) {
      case 0:
        return _transactions.where((t) {
          final d = DateTime(t.date.year, t.date.month, t.date.day);
          return d == today;
        }).toList();
      case 1:
        final weekAgo = today.subtract(const Duration(days: 6));
        return _transactions.where((t) {
          final d = DateTime(t.date.year, t.date.month, t.date.day);
          return !d.isBefore(weekAgo) && !d.isAfter(today);
        }).toList();
      case 2:
        return _transactions.where((t) {
          return t.date.year == now.year && t.date.month == now.month;
        }).toList();
      case 3:
      default:
        return List.from(_transactions);
    }
  }

  String get periodLabel {
    switch (selectedPeriod) {
      case 0:
        return 'اليوم';
      case 1:
        return 'آخر 7 أيام';
      case 2:
        return 'هذا الشهر';
      case 3:
      default:
        return 'كل الفترات';
    }
  }

  // الإجماليات حسب الفترة المختارة (للوحة التحكم)
  double get filteredIncome => filteredTransactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get filteredExpense => filteredTransactions
      .where((t) => t.isExpense)
      .fold(0, (sum, t) => sum + t.amount);

  double get filteredBalance => filteredIncome - filteredExpense;

  // الإجماليات الكلية (لكل الفترات) — تُستخدم في شاشة الحسابات مثلاً
  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.isExpense)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalBalance => totalIncome - totalExpense;

  /// إضافة: حفظ في قاعدة البيانات أولاً، ثم تحديث القائمة
  Future<void> addTransaction(AppTransaction transaction) async {
    await _db.insertTransaction(transaction);
    _transactions.insert(0, transaction);
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  /// تعديل: تحديث قاعدة البيانات ثم القائمة (مع إعادة الترتيب حسب التاريخ
    /// لأن التعديل قد يغيّر تاريخ المعاملة — قبل الإصلاح كان الترتيب يفسد)
  Future<void> updateTransaction(AppTransaction updated) async {
    await _db.updateTransaction(updated);
    final index = _transactions.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _transactions[index] = updated;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  /// حذف: حذف من قاعدة البيانات ثم القائمة
  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // التصنيفات والحسابات تُقرأ الآن من CategoriesProvider / AccountsProvider
  // (قاعدة البيانات) — الخطوة 4
}
