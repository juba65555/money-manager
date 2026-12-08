import 'package:flutter/material.dart';

import '../../data/database/database_helper.dart';
import '../../data/models/account_model.dart';
import '../../data/models/transaction_model.dart';

/// مزوّد الحسابات — الخطوة 4
/// الرصيد الحالي = الرصيد الافتتاحي + دخل الحساب - مصروف الحساب
/// (يُحسب من المعاملات، فلا يخرج عن السيطرة أبداً)
class AccountsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Account> _accounts = [];
  bool isLoading = true;

  AccountsProvider() {
    loadAccounts();
  }

  Future<void> loadAccounts() async {
    isLoading = true;
    notifyListeners();
    _accounts = await _db.getAllAccounts();
    isLoading = false;
    notifyListeners();
  }

  List<Account> get accounts => List.unmodifiable(_accounts);
  List<String> get accountNames => _accounts.map((a) => a.name).toList();

  /// الرصيد الحالي لحساب معين من قائمة المعاملات
  /// دخل يضيف، مصروف يخصم، تحويل يخصم من حساب المصدر ويضيف لحساب الوجهة.
  /// (قبل الإصلاح كان التحويل يُتجاهل تماماً فلا يتحرك المال بين الحسابات)
  double currentBalance(String accountName, List<AppTransaction> transactions) {
    final account = _accounts.firstWhere(
      (a) => a.name == accountName,
      orElse: () => Account(id: '', name: accountName, type: 'cash'),
    );
    double balance = account.initialBalance;
    for (final t in transactions) {
      if (t.isIncome && t.account == accountName) {
        balance += t.amount;
      } else if (t.isExpense && t.account == accountName) {
        balance -= t.amount;
      } else if (t.isTransfer) {
        if (t.account == accountName) balance -= t.amount;
        if (t.toAccount == accountName) balance += t.amount;
      }
    }
    return balance;
  }

  Future<void> addAccount(Account account) async {
    await _db.insertAccount(account);
    _accounts.add(account);
    notifyListeners();
  }

  Future<void> updateAccount(Account updated) async {
    await _db.updateAccount(updated);
    final i = _accounts.indexWhere((a) => a.id == updated.id);
    if (i != -1) {
      _accounts[i] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteAccount(String id) async {
    await _db.deleteAccount(id);
    _accounts.removeWhere((a) => a.id == id);
    notifyListeners();
  }
}
