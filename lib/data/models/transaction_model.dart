enum TransactionType { income, expense, transfer }

/// نموذج المعاملة — يُستخدم في لوحة التحكم الآن،
/// ويُكمل ربطه بقاعدة البيانات في الخطوة 3
class AppTransaction {
  final String id;
  final String title;
  final String category;
  final String account;

  /// حساب الوجهة للتحويلات فقط (null للدخل والمصروف).
  /// بدونه كان التحويل بلا معنى: يخصم من حساب ولا يصل لحساب آخر.
  final String? toAccount;
  final double amount;
  final TransactionType type;
  final DateTime date;

  const AppTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.account,
    this.toAccount,
    required this.amount,
    required this.type,
    required this.date,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
  bool get isTransfer => type == TransactionType.transfer;

  /// التحويل لخريطة SQLite — الخطوة 3
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'account': account,
      'to_account': toAccount,
      'amount': amount,
      'type': type.name, // 'income' / 'expense' / 'transfer'
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory AppTransaction.fromMap(Map<String, dynamic> map) {
    // نوع غير معروف (بيانات قديمة مثلاً) لا يجب أن يُسقط التطبيق:
    // يُعامل كمصروف بدلاً من رمي استثناء من byName.
    final type = TransactionType.values.where(
      (e) => e.name == (map['type'] as String? ?? ''),
    );
    return AppTransaction(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      account: map['account'] as String,
      toAccount: map['to_account'] as String?,
      amount: (map['amount'] as num).toDouble(),
      type: type.isEmpty ? TransactionType.expense : type.first,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    );
  }
}
