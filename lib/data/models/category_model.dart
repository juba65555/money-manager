import 'package:flutter/material.dart';

/// نموذج التصنيف — الخطوة 4
/// icon: اسم الأيقونة كنص (يُحوَّل لأيقونة في الواجهة)
/// color: قيمة اللون كرقم
class Category {
  final String id;
  final String name;
  final String type; // income / expense
  final String icon;
  final int color;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      icon: map['icon'] as String,
      color: map['color'] as int,
    );
  }

  Category copyWith({String? name, String? type, String? icon, int? color}) {
    return Category(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }

  Color get colorValue => Color(color);

  /// تحويل اسم الأيقونة المحفوظ لأيقونة Flutter
  IconData get iconData {
    switch (icon) {
      case 'work': return Icons.work;
      case 'restaurant': return Icons.restaurant;
      case 'directions_bus': return Icons.directions_bus;
      case 'receipt': return Icons.receipt;
      case 'shopping_bag': return Icons.shopping_bag;
      case 'local_hospital': return Icons.local_hospital;
      case 'movie': return Icons.movie;
      case 'home': return Icons.home;
      case 'school': return Icons.school;
      case 'sports': return Icons.sports_soccer;
      case 'gift': return Icons.card_giftcard;
      case 'savings': return Icons.savings;
      default: return Icons.category;
    }
  }

  // الأيقونات المتاحة عند إضافة تصنيف جديد
  static const Map<String, IconData> availableIcons = {
    'restaurant': Icons.restaurant,
    'directions_bus': Icons.directions_bus,
    'receipt': Icons.receipt,
    'shopping_bag': Icons.shopping_bag,
    'local_hospital': Icons.local_hospital,
    'movie': Icons.movie,
    'home': Icons.home,
    'school': Icons.school,
    'sports': Icons.sports_soccer,
    'gift': Icons.card_giftcard,
    'savings': Icons.savings,
    'work': Icons.work,
  };

  // الألوان المتاحة عند إضافة تصنيف جديد
  static const List<int> availableColors = [
    0xFF2E9E5B, 0xFFE67E22, 0xFF2563EB, 0xFFD64545,
    0xFF9B59B6, 0xFF16A085, 0xFFF39C12, 0xFF607D8B,
  ];
}
