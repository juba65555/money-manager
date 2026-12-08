import 'package:flutter/material.dart';

import '../../data/database/database_helper.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/transaction_model.dart';

/// مزوّد الميزانية — الخطوة 6
/// ميزانية شهرية لكل تصنيف مصروف، للشهر الحالي فقط.
/// المصروف الفعلي يُحسب من المعاملات، لا من رقم محفوظ.
class BudgetsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Budget> _budgets = [];
  bool isLoading = true;

  BudgetsProvider() {
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    isLoading = true;
    notifyListeners();
    _budgets = await _db.getBudgetsForMonth(Budget.currentMonth());
    isLoading = false;
    notifyListeners();
  }

  List<Budget> get budgets => List.unmodifiable(_budgets);

  /// ما تم صرفه فعلاً على تصنيف معين في الشهر الحالي
  double spentFor(String category, List<AppTransaction> transactions) {
    final now = DateTime.now();
    return transactions
        .where((t) =>
            t.isExpense &&
            t.category == category &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double remainingFor(Budget b, List<AppTransaction> transactions) {
    return b.monthlyLimit - spentFor(b.category, transactions);
  }

  double percentFor(Budget b, List<AppTransaction> transactions) {
    if (b.monthlyLimit <= 0) return 0;
    return spentFor(b.category, transactions) / b.monthlyLimit;
  }

  bool isOver(Budget b, List<AppTransaction> transactions) {
    return spentFor(b.category, transactions) > b.monthlyLimit;
  }

  /// التصنيفات التي تجاوزت ميزانيتها هذا الشهر — للتنبيه في لوحة التحكم
  List<Budget> overBudgets(List<AppTransaction> transactions) {
    return _budgets.where((b) => isOver(b, transactions)).toList();
  }

  /// إضافة أو تحديث: ميزانية واحدة لكل تصنيف في الشهر
  Future<void> setBudget(String category, double monthlyLimit) async {
    final existing = _budgets.where((b) => b.category == category);
    if (existing.isNotEmpty) {
      final updated =
          existing.first.copyWith(monthlyLimit: monthlyLimit);
      await _db.updateBudget(updated);
      final i = _budgets.indexWhere((b) => b.id == updated.id);
      _budgets[i] = updated;
    } else {
      final budget = Budget(
        id: '${Budget.currentMonth()}_$category',
        category: category,
        monthlyLimit: monthlyLimit,
        month: Budget.currentMonth(),
      );
      await _db.insertBudget(budget);
      _budgets.add(budget);
    }
    notifyListeners();
  }

  Future<void> deleteBudget(String id) async {
    await _db.deleteBudget(id);
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
  }
}
