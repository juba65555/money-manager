/// نموذج الحساب — الخطوة 4
/// balance هنا هو الرصيد الافتتاحي، والرصيد الحالي يُحسب في
/// AccountsProvider من المعاملات (افتتاحي + دخل - مصروف)
class Account {
  final String id;
  final String name;
  final String type; // cash / card / wallet
  final double initialBalance;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    this.initialBalance = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': initialBalance,
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      initialBalance: (map['balance'] as num).toDouble(),
    );
  }

  Account copyWith({String? name, String? type, double? initialBalance}) {
    return Account(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
    );
  }
}
