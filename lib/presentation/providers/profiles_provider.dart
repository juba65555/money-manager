import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/database_helper.dart';
import '../../data/models/profile.dart';

/// مزوّد الملفات الشخصية (تبويبات الأشخاص)
/// كل شخص: تبويب مستقل، وقاعدة بيانات مستقلة، وحسابات ومعاملات وميزانية لوحده
class ProfilesProvider extends ChangeNotifier {
  static const String _profilesKey = 'profiles';
  static const String _currentKey = 'current_profile_id';

  List<AppProfile> _profiles = const [
    AppProfile(id: 'profile_me', name: 'توت'),
  ];
  String _currentId = 'profile_me';

  ProfilesProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_profilesKey);
      if (raw != null) {
        final list = jsonDecode(raw) as List;
        final loaded = list
            .map((e) => AppProfile.fromJson(e as Map<String, dynamic>))
            .toList();
        // قائمة فارغة أو تالفة لا يجب أن تُسقط التطبيق عند بدئه
        if (loaded.isNotEmpty) _profiles = loaded;
      }
      _currentId = prefs.getString(_currentKey) ?? 'profile_me';
      if (!_profiles.any((p) => p.id == _currentId)) {
        _currentId = _profiles.first.id;
      }
    } catch (_) {
      // بيانات محفوظة تالفة: نرجع للملف الافتراضي بدلاً من الانهيار
      _profiles = const [AppProfile(id: 'profile_me', name: 'توت')];
      _currentId = 'profile_me';
    }
    // تأكد أن قاعدة البيانات المفتوحة هي للملف الحالي
    await DatabaseHelper.instance.setProfile(_currentId);
    notifyListeners();
  }

  List<AppProfile> get profiles => List.unmodifiable(_profiles);
  String get currentId => _currentId;
  AppProfile get current =>
      _profiles.firstWhere((p) => p.id == _currentId);

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _profilesKey,
      jsonEncode(_profiles.map((p) => p.toJson()).toList()),
    );
    await prefs.setString(_currentKey, _currentId);
  }

  /// إضافة تبويب لشخص جديد — قاعدة بيانات جديدة فارغة باسمه
  Future<AppProfile> addProfile(String name) async {
    final profile = AppProfile(
      id: 'profile_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
    );
    _profiles.add(profile);
    await _save();
    notifyListeners();
    return profile;
  }

  /// التبديل بين التبويبات: يبدّل قاعدة البيانات، والمزوّدات الأخرى تعيد التحميل
  Future<void> switchTo(String id) async {
    if (id == _currentId) return;
    _currentId = id;
    await DatabaseHelper.instance.setProfile(id);
    await _save();
    notifyListeners();
  }

  Future<void> deleteProfile(String id) async {
    if (_profiles.length <= 1) return; // لازم يفضل تبويب واحد على الأقل
    _profiles.removeWhere((p) => p.id == id);
    if (_currentId == id) {
      _currentId = _profiles.first.id;
      await DatabaseHelper.instance.setProfile(_currentId);
    }
    await DatabaseHelper.instance.deleteProfileDatabase(id);
    await _save();
    notifyListeners();
  }
}
