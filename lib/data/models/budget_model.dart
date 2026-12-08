/// نموذج الميزانية الشهرية — الخطوة 6
/// ميزانية واحدة لكل تصنيف في كل شهر.
/// month بصيغة 'YYYY-MM' مثل '2026-12'
class Budget {
  final String id;
  final String category;
  final double monthlyLimit;
  final String month;

  const Budget({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    required this.month,
  });

  /// شهر حالي بصيغة YYYY-MM
  static String currentMonth() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'monthly_limit': monthlyLimit,
      'month': month,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as String,
      category: map['category'] as String,
      monthlyLimit: (map['monthly_limit'] as num).toDouble(),
      month: map['month'] as String,
    );
  }

  Budget copyWith({String? category, double? monthlyLimit, String? month}) {
    return Budget(
      id: id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      month: month ?? this.month,
    );
  }
}
