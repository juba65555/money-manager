import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/transaction_model.dart';
import '../providers/settings_provider.dart';
import '../providers/transactions_provider.dart';
import 'add_transaction_screen.dart';

/// شاشة المعاملات الكاملة — الخطوة 2
/// قائمة بكل المعاملات + تعديل وحذف
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  String _format(double amount, String symbol) {
    final f = NumberFormat('#,##0', 'ar');
    return '${f.format(amount)} $symbol';
  }

  Future<void> _confirmDelete(BuildContext context, AppTransaction t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المعاملة'),
        content: Text('هل أنت متأكد من حذف "${t.title}"؟'),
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
    if (ok == true && context.mounted) {
      context.read<TransactionsProvider>().deleteTransaction(t.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف المعاملة')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionsProvider>();
    final currencySymbol = context.watch<SettingsProvider>().currencySymbol;
    // الخطوة 5: نفس فلترة لوحة التحكم (يومي/أسبوعي/شهري/إجمالي)
    final list = provider.filteredTransactions;

    return Scaffold(
      appBar: AppBar(title: const Text('المعاملات'), centerTitle: true),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SegmentedButton<int>(
                    segments: List.generate(
                      AppConstants.periodTabs.length,
                      (i) => ButtonSegment(
                        value: i,
                        label: Text(AppConstants.periodTabs[i]),
                      ),
                    ),
                    selected: {provider.selectedPeriod},
                    onSelectionChanged: (s) => provider.setPeriod(s.first),
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? Center(
                          child: Text(
                            'لا توجد معاملات في ${provider.periodLabel} — اضغط + لإضافة معاملة',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                final t = list[index];
                return Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: AppTheme.expenseRed,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    await _confirmDelete(context, t);
                    return false; // الحذف يتم من نافذة التأكيد فقط
                  },
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: t.isTransfer
                          ? AppTheme.primaryBlue.withOpacity(0.15)
                          : t.isIncome
                              ? AppTheme.incomeGreen.withOpacity(0.15)
                              : AppTheme.expenseRed.withOpacity(0.15),
                      child: Icon(
                        t.isTransfer
                            ? Icons.swap_horiz
                            : t.isIncome
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                        color: t.isTransfer
                            ? AppTheme.primaryBlue
                            : t.isIncome
                                ? AppTheme.incomeGreen
                                : AppTheme.expenseRed,
                      ),
                    ),
                    title: Text(t.title),
                    subtitle: Text(
                      t.isTransfer && t.toAccount != null
                          ? '${t.category} • ${t.account} ← ${t.toAccount} • ${DateFormat('d/M/yyyy', 'ar').format(t.date)}'
                          : '${t.category} • ${t.account} • ${DateFormat('d/M/yyyy', 'ar').format(t.date)}',
                    ),
                    trailing: Text(
                      t.isTransfer
                          ? _format(t.amount, currencySymbol)
                          : '${t.isIncome ? '+' : '-'} ${_format(t.amount, currencySymbol)}',
                      style: TextStyle(
                        color: t.isTransfer
                            ? AppTheme.primaryBlue
                            : t.isIncome
                                ? AppTheme.incomeGreen
                                : AppTheme.expenseRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // تعديل: الضغط على المعاملة يفتح نفس شاشة الإضافة في وضع التعديل
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTransactionScreen(existing: t),
                        ),
                      );
                    },
                    onLongPress: () => _confirmDelete(context, t),
                  ),
                );
              },
            ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        tooltip: 'إضافة معاملة',
        child: const Icon(Icons.add),
      ),
    );
  }
}
