import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/account_model.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// DatabaseHelper — الخطوة 3
/// قاعدة بيانات محلية SQLite، تعمل دون إنترنت (Offline-First).
/// Singleton: نسخة واحدة من قاعدة البيانات في كل التطبيق.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const int _dbVersion = 3;

  static const String tableTransactions = 'transactions';
  static const String tableAccounts = 'accounts';
  static const String tableCategories = 'categories';
  static const String tableBudgets = 'budgets';

  Database? _db;

  // ===== ملفات شخصية: كل شخص له ملف قاعدة بيانات مستقل =====
  String _currentProfileId = 'profile_me';

  /// التبديل لملف شخصي آخر: إغلاق قاعدة البيانات الحالية وفتح ملف الشخص الجديد
  /// (ملف جديد يُنشأ ويُملأ بالبيانات الجاهزة عند أول فتح له)
  Future<void> setProfile(String profileId) async {
    if (profileId == _currentProfileId && _db != null) return;
    await _db?.close();
    _db = null;
    _currentProfileId = profileId;
  }

  /// حذف ملف قاعدة بيانات ملف شخصي محذوف
  Future<void> deleteProfileDatabase(String profileId) async {
    final path = join(
      await getDatabasesPath(),
      'money_manager_$profileId.db',
    );
    await deleteDatabase(path);
  }

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    // ملف مستقل لكل ملف شخصي: money_manager_profile_me.db وهكذا
    final path = join(
      await getDatabasesPath(),
      'money_manager_$_currentProfileId.db',
    );
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ترقية قاعدة بيانات موجودة:
  // v1 -> v2: إضافة جدول الميزانيات
  // v2 -> v3: إضافة عمود حساب الوجهة للتحويلات
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableBudgets (
          id TEXT PRIMARY KEY,
          category TEXT NOT NULL,
          monthly_limit REAL NOT NULL,
          month TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      // ALTER TABLE يفشل لو العمود موجود أصلاً (ترقية جزئية سابقة)،
      // فنتجاهل الخطأ في هذه الحالة فقط.
      try {
        await db.execute(
          'ALTER TABLE $tableTransactions ADD COLUMN to_account TEXT',
        );
      } catch (_) {
        // العمود موجود بالفعل — لا شيء نفعله
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // جدول المعاملات
    await db.execute('''
      CREATE TABLE $tableTransactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        account TEXT NOT NULL,
        to_account TEXT,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        date INTEGER NOT NULL
      )
    ''');

    // جدول الحسابات — يُستخدم في الخطوة 4
    await db.execute('''
      CREATE TABLE $tableAccounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0
      )
    ''');

    // جدول التصنيفات — يُستخدم في الخطوة 4
    await db.execute('''
      CREATE TABLE $tableCategories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT NOT NULL,
        color INTEGER NOT NULL
      )
    ''');

    // جدول الميزانيات الشهرية — الخطوة 6
    await db.execute('''
      CREATE TABLE $tableBudgets (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        monthly_limit REAL NOT NULL,
        month TEXT NOT NULL
      )
    ''');

    // بيانات أولية: الحسابات والتصنيفات الجاهزة
    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    const accounts = [
      {'id': 'cash', 'name': 'نقدي', 'type': 'cash', 'balance': 0.0},
      {'id': 'card', 'name': 'بطاقة بنكية', 'type': 'card', 'balance': 0.0},
      {'id': 'wallet', 'name': 'محفظة إلكترونية', 'type': 'wallet', 'balance': 0.0},
    ];
    for (final a in accounts) {
      await db.insert(tableAccounts, a);
    }

    const categories = [
      {'id': 'salary', 'name': 'راتب', 'type': 'income', 'icon': 'work', 'color': 0xFF2E9E5B},
      {'id': 'food', 'name': 'طعام', 'type': 'expense', 'icon': 'restaurant', 'color': 0xFFE67E22},
      {'id': 'transport', 'name': 'مواصلات', 'type': 'expense', 'icon': 'directions_bus', 'color': 0xFF2563EB},
      {'id': 'bills', 'name': 'فواتير', 'type': 'expense', 'icon': 'receipt', 'color': 0xFFD64545},
      {'id': 'shopping', 'name': 'تسوق', 'type': 'expense', 'icon': 'shopping_bag', 'color': 0xFF9B59B6},
      {'id': 'health', 'name': 'صحة', 'type': 'expense', 'icon': 'local_hospital', 'color': 0xFF16A085},
      {'id': 'entertainment', 'name': 'ترفيه', 'type': 'expense', 'icon': 'movie', 'color': 0xFFF39C12},
    ];
    for (final c in categories) {
      await db.insert(tableCategories, c);
    }
  }

  // ================= المعاملات: CRUD =================

  Future<List<AppTransaction>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query(
      tableTransactions,
      orderBy: 'date DESC',
    );
    return maps.map(AppTransaction.fromMap).toList();
  }

  Future<void> insertTransaction(AppTransaction t) async {
    final db = await database;
    await db.insert(
      tableTransactions,
      t.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTransaction(AppTransaction t) async {
    final db = await database;
    await db.update(
      tableTransactions,
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete(
      tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= الحسابات: CRUD — الخطوة 4 =================

  Future<List<Account>> getAllAccounts() async {
    final db = await database;
    final maps = await db.query(tableAccounts);
    return maps.map(Account.fromMap).toList();
  }

  Future<void> insertAccount(Account a) async {
    final db = await database;
    await db.insert(tableAccounts, a.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateAccount(Account a) async {
    final db = await database;
    await db.update(tableAccounts, a.toMap(),
        where: 'id = ?', whereArgs: [a.id]);
  }

  Future<void> deleteAccount(String id) async {
    final db = await database;
    await db.delete(tableAccounts, where: 'id = ?', whereArgs: [id]);
  }

  // ================= التصنيفات: CRUD — الخطوة 4 =================

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final maps = await db.query(tableCategories);
    return maps.map(Category.fromMap).toList();
  }

  Future<void> insertCategory(Category c) async {
    final db = await database;
    await db.insert(tableCategories, c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateCategory(Category c) async {
    final db = await database;
    await db.update(tableCategories, c.toMap(),
        where: 'id = ?', whereArgs: [c.id]);
  }

  Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete(tableCategories, where: 'id = ?', whereArgs: [id]);
  }

  // ================= الميزانيات: CRUD — الخطوة 6 =================

  Future<List<Budget>> getBudgetsForMonth(String month) async {
    final db = await database;
    final maps = await db.query(
      tableBudgets,
      where: 'month = ?',
      whereArgs: [month],
    );
    return maps.map(Budget.fromMap).toList();
  }

  Future<void> insertBudget(Budget b) async {
    final db = await database;
    await db.insert(tableBudgets, b.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateBudget(Budget b) async {
    final db = await database;
    await db.update(tableBudgets, b.toMap(),
        where: 'id = ?', whereArgs: [b.id]);
  }

  Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete(tableBudgets, where: 'id = ?', whereArgs: [id]);
  }

  /// إجماليات سريعة من قاعدة البيانات نفسها (بدل حسابها في الذاكرة)
  Future<double> getTotalByType(TransactionType type) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM $tableTransactions WHERE type = ?',
      [type.name],
    );
    final total = result.first['total'];
    return total == null ? 0 : (total as num).toDouble();
  }
}
