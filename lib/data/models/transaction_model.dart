enum TransactionType { income, expense, transfer }

/// نموذج المعاملة — يُستخدم في لوحة التحكم الآن،
/// ويُكمل ربطه بقاعدة البيانات في الخطوة 3
class AppTransaction {
  final String id;
  final String title;
  final String category;
  final String account;
  final double amount;
  final TransactionType type;
  final DateTime date;

  const AppTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.account,
    required this.amount,
    required this.type,
    required this.date,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  /// التحويل لخريطة SQLite — الخطوة 3
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'account': account,
      'amount': amount,
      'type': type.name, // 'income' / 'expense' / 'transfer'
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory AppTransaction.fromMap(Map<String, dynamic> map) {
    return AppTransaction(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      account: map['account'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.byName(map['type'] as String),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    );
  }
}
