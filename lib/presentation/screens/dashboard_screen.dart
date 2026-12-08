import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../providers/budgets_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/transactions_provider.dart';
import 'budgets_screen.dart';

/// شاشة البداية: لوحة التحكم — الخطوة 1
/// تعرض: الرصيد، الدخل، المصروفات + تبويبات يومي/أسبوعي/شهري/إجمالي
/// + قائمة المعاملات (تاريخ، تصنيف، وصف، حساب، مبلغ أخضر/أحمر)
/// + Bottom Navigation Bar: الرئيسية، المعاملات، التقارير، الإعدادات
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _format(double amount, String symbol) {
    final f = NumberFormat('#,##0', 'ar');
    return '${f.format(amount)} $symbol';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionsProvider>();
    final currencySymbol = context.watch<SettingsProvider>().currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ===== تنبيه تجاوز الميزانية — الخطوة 6 =====
          Builder(
            builder: (context) {
              final over = context
                  .watch<BudgetsProvider>()
                  .overBudgets(provider.transactions);
              if (over.isEmpty) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const BudgetsScreen()),
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'تجاوزت ميزانية: ${over.map((b) => b.category).join('، ')}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // ===== بطاقة الرصيد =====
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  'الرصيد — ${provider.periodLabel}',
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  _format(provider.filteredBalance, currencySymbol),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryItem('الدخل', provider.filteredIncome, AppTheme.incomeGreen, currencySymbol),
                    _summaryItem('المصروفات', provider.filteredExpense, AppTheme.expenseRed, currencySymbol),
                  ],
                ),
              ],
            ),
          ),

          // ===== تبويبات العرض: يومي / أسبوعي / شهري / إجمالي =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
          const SizedBox(height: 12),

          // ===== قائمة المعاملات — حسب الفترة المختارة =====
          Expanded(
            child: provider.filteredTransactions.isEmpty
                ? Center(
                    child: Text(
                      'لا توجد معاملات في ${provider.periodLabel}',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
              itemCount: provider.filteredTransactions.length,
              itemBuilder: (context, index) {
                final t = provider.filteredTransactions[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: t.isIncome
                        ? AppTheme.incomeGreen.withOpacity(0.15)
                        : AppTheme.expenseRed.withOpacity(0.15),
                    child: Icon(
                      t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: t.isIncome
                          ? AppTheme.incomeGreen
                          : AppTheme.expenseRed,
                    ),
                  ),
                  title: Text(t.title),
                  subtitle: Text(
                    '${t.category} • ${t.account} • ${DateFormat('d/M/yyyy', 'ar').format(t.date)}',
                  ),
                  trailing: Text(
                    '${t.isIncome ? '+' : '-'} ${_format(t.amount, currencySymbol)}',
                    style: TextStyle(
                      color: t.isIncome
                          ? AppTheme.incomeGreen
                          : AppTheme.expenseRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // التنقل السفلي الآن في HomeScreen (الخطوة 2)
      // زر الإضافة موجود في شاشة المعاملات
    );
  }

  Widget _summaryItem(String label, double amount, Color color, String symbol) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 4),
        Text(
          _format(amount, symbol),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
