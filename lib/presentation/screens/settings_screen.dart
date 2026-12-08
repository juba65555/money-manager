import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/currency.dart';
import '../../data/services/export_service.dart';
import '../providers/settings_provider.dart';
import '../providers/transactions_provider.dart';
import 'accounts_screen.dart';
import 'budgets_screen.dart';
import 'categories_screen.dart';

/// شاشة الإعدادات — الخطوة 8
/// روابط لإدارة الحسابات والتصنيفات والميزانية + تصدير البيانات
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _export(
    BuildContext context, {
    required bool excel,
  }) async {
    final transactions =
        context.read<TransactionsProvider>().transactions;
    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد معاملات لتصديرها')),
      );
      return;
    }
    try {
      if (excel) {
        await ExportService.exportExcel(transactions);
      } else {
        await ExportService.exportCsv(transactions);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إنشاء ملف التصدير')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر التصدير: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), centerTitle: true),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('الحسابات'),
            subtitle: const Text('إضافة وتعديل الحسابات وتتبع أرصدتها'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AccountsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('التصنيفات'),
            subtitle: const Text('تصنيفات مخصصة بأيقونات وألوان'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoriesScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.pie_chart),
            title: const Text('الميزانية الشهرية'),
            subtitle: const Text('حد شهري لكل تصنيف وتنبيه عند التجاوز'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BudgetsScreen()),
              );
            },
          ),
          // ===== اختيار العملة — كل عملات دول العالم =====
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('العملة'),
            subtitle: Text(
              '${context.watch<SettingsProvider>().currency.name} '
              '(${context.watch<SettingsProvider>().currency.code})',
            ),
            trailing: const Icon(Icons.chevron_left),
            onTap: () async {
              final settings = context.read<SettingsProvider>();
              final chosen = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('اختر العملة'),
                  content: SizedBox(
                    width: double.maxFinite,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: AppCurrency.all.length,
                      itemBuilder: (ctx, i) {
                        final c = AppCurrency.all[i];
                        return ListTile(
                          title: Text('${c.name} (${c.code})'),
                          subtitle: Text(c.symbol),
                          trailing: c.code == settings.currencyCode
                              ? const Icon(Icons.check, color: Colors.green)
                              : null,
                          onTap: () => Navigator.pop(ctx, c.code),
                        );
                      },
                    ),
                  ),
                ),
              );
              if (chosen != null) {
                await settings.setCurrency(chosen);
              }
            },
          ),
          // ===== الوضع الليلي — اختيار يدوي فعلي (نهاري/ليلي/حسب الهاتف) =====
          // قبل الإصلاح كان سطراً بلا عمل والوضع يتبع الهاتف دائماً
          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text('المظهر'),
            subtitle: Text(
              switch (context.watch<SettingsProvider>().themeMode) {
                ThemeMode.light => 'نهاري',
                ThemeMode.dark => 'ليلي',
                ThemeMode.system => 'حسب إعدادات الهاتف',
              },
            ),
            trailing: const Icon(Icons.chevron_left),
            onTap: () async {
              final settings = context.read<SettingsProvider>();
              final chosen = await showDialog<ThemeMode>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  title: const Text('اختر المظهر'),
                  children: [
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, ThemeMode.system),
                      child: const Text('حسب إعدادات الهاتف'),
                    ),
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, ThemeMode.light),
                      child: const Text('نهاري'),
                    ),
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, ThemeMode.dark),
                      child: const Text('ليلي'),
                    ),
                  ],
                ),
              );
              if (chosen != null) {
                await settings.setThemeMode(chosen);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.file_download),
            title: const Text('تصدير CSV'),
            subtitle: const Text('ملف يفتح في Excel — مشاركته واتساب أو إيميل'),
            trailing: const Icon(Icons.share),
            onTap: () => _export(context, excel: false),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart),
            title: const Text('تصدير Excel (.xlsx)'),
            subtitle: const Text('ملف Excel حقيقي بكل المعاملات'),
            trailing: const Icon(Icons.share),
            onTap: () => _export(context, excel: true),
          ),
        ],
      ),
    );
  }
}
