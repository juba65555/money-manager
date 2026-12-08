import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/profile.dart';
import '../providers/accounts_provider.dart';
import '../providers/budgets_provider.dart';
import '../providers/categories_provider.dart';
import '../providers/profiles_provider.dart';
import '../providers/transactions_provider.dart';

/// تبويبات الأشخاص في أعلى التطبيق
/// تبويب لكل شخص، وكل تبويب بحساباته ومعاملاته وميزانيته لوحده
class ProfileTabs extends StatelessWidget {
  const ProfileTabs({super.key});

  Future<void> _addProfile(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تبويب جديد لشخص آخر'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'اسم الشخص (مثال: أحمد)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    await context.read<ProfilesProvider>().addProfile(name);
  }

  Future<void> _switchTo(BuildContext context, String id) async {
    // 1) بدّل الملف الشخصي وقاعدة البيانات
    await context.read<ProfilesProvider>().switchTo(id);
    if (!context.mounted) return;
    // 2) أعد تحميل كل البيانات من قاعدة بيانات الشخص الجديد
    await Future.wait([
      context.read<TransactionsProvider>().loadTransactions(),
      context.read<AccountsProvider>().loadAccounts(),
      context.read<CategoriesProvider>().loadCategories(),
      context.read<BudgetsProvider>().loadBudgets(),
    ]);
  }

  /// حذف تبويب شخص (ضغطة مطوّلة على التبويب) — قبل الإصلاح كان
  /// deleteProfile موجوداً في المزوّد بلا أي واجهة تستدعيه
  Future<void> _deleteProfile(BuildContext context, AppProfile p) async {
    final profiles = context.read<ProfilesProvider>();
    if (profiles.profiles.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يمكن حذف التبويب الوحيد المتبقي')),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف التبويب'),
        content: Text(
          'سيتم حذف تبويب "${p.name}" وكل بياناته (حساباته ومعاملاته وميزانيته) نهائياً. هل أنت متأكد؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await profiles.deleteProfile(p.id);
    if (!context.mounted) return;
    // بعد الحذف (خصوصاً لو كان التبويب الحالي) أعد تحميل بيانات التبويب الحالي
    await Future.wait([
      context.read<TransactionsProvider>().loadTransactions(),
      context.read<AccountsProvider>().loadAccounts(),
      context.read<CategoriesProvider>().loadCategories(),
      context.read<BudgetsProvider>().loadBudgets(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final profilesProvider = context.watch<ProfilesProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ...profilesProvider.profiles.map((p) {
              final selected = p.id == profilesProvider.currentId;
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GestureDetector(
                  onLongPress: () => _deleteProfile(context, p),
                  child: ChoiceChip(
                    label: Text(p.name),
                    selected: selected,
                    onSelected: (_) => _switchTo(context, p.id),
                  ),
                ),
              );
            }),
            // زر إضافة تبويب لشخص آخر
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: const Text('شخص آخر'),
                onPressed: () => _addProfile(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
