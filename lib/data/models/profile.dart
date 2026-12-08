/// ملف شخصي داخل التطبيق — كل شخص له حساباته ومعاملاته وميزانيته لوحده
/// كل ملف شخصي له قاعدة بيانات محلية مستقلة باسمه
class AppProfile {
  final String id;
  final String name;

  const AppProfile({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory AppProfile.fromJson(Map<String, dynamic> json) {
    return AppProfile(id: json['id'] as String, name: json['name'] as String);
  }
}
