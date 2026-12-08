import 'package:flutter/material.dart';

import '../../data/database/database_helper.dart';
import '../../data/models/category_model.dart';

/// مزوّد التصنيفات — الخطوة 4
class CategoriesProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Category> _categories = [];
  bool isLoading = true;

  CategoriesProvider() {
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading = true;
    notifyListeners();
    _categories = await _db.getAllCategories();
    isLoading = false;
    notifyListeners();
  }

  List<Category> get categories => List.unmodifiable(_categories);

  List<Category> get incomeCategories =>
      _categories.where((c) => c.type == 'income').toList();

  List<Category> get expenseCategories =>
      _categories.where((c) => c.type == 'expense').toList();

  List<String> incomeCategoryNames() =>
      incomeCategories.map((c) => c.name).toList();

  List<String> expenseCategoryNames() =>
      expenseCategories.map((c) => c.name).toList();

  Future<void> addCategory(Category category) async {
    await _db.insertCategory(category);
    _categories.add(category);
    notifyListeners();
  }

  Future<void> updateCategory(Category updated) async {
    await _db.updateCategory(updated);
    final i = _categories.indexWhere((c) => c.id == updated.id);
    if (i != -1) {
      _categories[i] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
