import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/budget_model.dart';
import '../providers/budgets_provider.dart';
import '../providers/categories_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/transactions_provider.dart';

/// شاشة الميزانية الشهرية — الخطوة 6
/// لكل تصنيف مصروف: الحد الشهري، ما تم صرفه، شريط تقدم، وتنبيه عند التجاوز
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  String _format(double amount, String symbol) {
    final f = NumberFormat('#,##0', 'ar');
    return '${f.format(amount)} $symbol';
  }

  Color _progressColor(double percent) {
    if (percent >= 1) return Colors.red;
    if (percent >= 0.8) return Colors.orange;
    return Colors.green;
  }

  Future<void> _showBudgetDialog(BuildContext context) async {
    final categories =
        context.read<CategoriesProvider>().expenseCategoryNames();
    // قبل الإصلاح كان categories.first يرمي استثناءً ويسقط التطبيق
    // لو لم توجد تصنيفات مصروف بعد
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف تصنيف مصروف أولاً من شاشة التصنيفات')),
      );
      return;
    }
    String category = categories.first;
    final amountController = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('تحديد ميزانية شهرية'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'التصنيف'),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الحد الشهري',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !context.mounted) return;
    final limit = double.tryParse(amountController.text);
    if (limit == null || limit <= 0) return;
    await context.read<BudgetsProvider>().setBudget(category, limit);
  }

  @override
  Widget build(BuildContext context) {
    final budgetsProvider = context.watch<BudgetsProvider>();
    final currencySymbol = context.watch<SettingsProvider>().currencySymbol;
    final transactions =
        context.watch<TransactionsProvider>().transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('الميزانية الشهرية'), centerTitle: true),
      body: budgetsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : budgetsProvider.budgets.isEmpty
              ? const Center(
                  child: Text(
                    'لا توجد ميزانيات بعد\nاضغط + لتحديد ميزانية لتصنيف',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: budgetsProvider.budgets.length,
                  itemBuilder: (context, index) {
                    final Budget b = budgetsProvider.budgets[index];
                    final spent =
                        budgetsProvider.spentFor(b.category, transactions);
                    final percent =
                        budgetsProvider.percentFor(b, transactions);
                    final remaining =
                        budgetsProvider.remainingFor(b, transactions);
                    final over = budgetsProvider.isOver(b, transactions);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  b.category,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (over)
                                  const Chip(
                                    label: Text('تجاوزت الميزانية!'),
                                    backgroundColor: Colors.red,
                                    labelStyle:
                                        TextStyle(color: Colors.white),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: percent.clamp(0, 1),
                              minHeight: 10,
                              backgroundColor: Colors.grey.shade300,
                              valueColor: AlwaysStoppedAnimation(
                                _progressColor(percent),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'صرفت ${_format(spent, currencySymbol)} من ${_format(b.monthlyLimit, currencySymbol)} '
                              '(${(percent * 100).toStringAsFixed(0)}%)',
                            ),
                            Text(
                              remaining >= 0
                                  ? 'متبقٍ ${_format(remaining, currencySymbol)}'
                                  : 'تجاوزت بـ ${_format(-remaining, currencySymbol)}',
                              style: TextStyle(
                                color: over ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: () async {
                                  await context
                                      .read<BudgetsProvider>()
                                      .deleteBudget(b.id);
                                },
                                child: const Text('حذف الميزانية',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBudgetDialog(context),
        tooltip: 'إضافة ميزانية',
        child: const Icon(Icons.add),
      ),
    );
  }
}
