import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/transaction_model.dart';
import '../providers/settings_provider.dart';
import '../providers/transactions_provider.dart';

/// شاشة التقارير — الخطوة 7
/// Pie Chart: المصروفات حسب التصنيف
/// Line Chart: الدخل والمصروف يومياً في آخر 7 أيام
/// كلاهما يتبع الفترة المختارة في لوحة التحكم (للدائري) وآخر 7 أيام (للخطي)
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const List<Color> _palette = [
    Color(0xFF2563EB),
    Color(0xFF2E9E5B),
    Color(0xFFE67E22),
    Color(0xFFD64545),
    Color(0xFF9B59B6),
    Color(0xFF16A085),
    Color(0xFFF39C12),
    Color(0xFF607D8B),
  ];

  String _format(double amount, String symbol) {
    final f = NumberFormat('#,##0', 'ar');
    return '${f.format(amount)} $symbol';
  }

  /// تجميع المصروفات حسب التصنيف
  Map<String, double> _expenseByCategory(List<AppTransaction> list) {
    final map = <String, double>{};
    for (final t in list) {
      if (!t.isExpense) continue;
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  /// إجمالي يوم معين (آخر 7 أيام)
  double _dayTotal(List<AppTransaction> list, DateTime day, bool income) {
    return list
        .where((t) =>
            (income ? t.isIncome : t.isExpense) &&
            t.date.year == day.year &&
            t.date.month == day.month &&
            t.date.day == day.day)
        .fold(0, (sum, t) => sum + t.amount);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionsProvider>();
    final currencySymbol = context.watch<SettingsProvider>().currencySymbol;
    final filtered = provider.filteredTransactions;
    final byCategory = _expenseByCategory(filtered);
    final totalExpense = byCategory.values.fold(0.0, (a, b) => a + b);

    // آخر 7 أيام للرسم الخطي
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)),
    );
    final incomeSpots = <FlSpot>[];
    final expenseSpots = <FlSpot>[];
    for (var i = 0; i < days.length; i++) {
      incomeSpots.add(FlSpot(
        i.toDouble(),
        _dayTotal(provider.transactions, days[i], true),
      ));
      expenseSpots.add(FlSpot(
        i.toDouble(),
        _dayTotal(provider.transactions, days[i], false),
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('التقارير'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المصروفات حسب التصنيف — ${provider.periodLabel}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (byCategory.isEmpty)
              const Center(child: Text('لا توجد مصروفات في هذه الفترة'))
            else ...[
              SizedBox(
                height: 220,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: byCategory.entries.toList().asMap().entries.map((e) {
                      final index = e.key;
                      final entry = e.value;
                      final percent = totalExpense == 0
                          ? 0
                          : entry.value / totalExpense * 100;
                      return PieChartSectionData(
                        value: entry.value,
                        color: _palette[index % _palette.length],
                        title: '${percent.toStringAsFixed(0)}%',
                        radius: 60,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // مفتاح الألوان: اسم التصنيف + المبلغ
              ...byCategory.entries.toList().asMap().entries.map((e) {
                final index = e.key;
                final entry = e.value;
                return ListTile(
                  leading: CircleAvatar(
                    radius: 8,
                    backgroundColor: _palette[index % _palette.length],
                  ),
                  title: Text(entry.key),
                  trailing: Text(
                    _format(entry.value, currencySymbol),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }),
            ],

            const SizedBox(height: 24),
            const Text(
              'الدخل والمصروف — آخر 7 أيام',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final i = value.toInt();
                          if (i < 0 || i >= days.length) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            DateFormat('d/M', 'ar').format(days[i]),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: incomeSpots,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: expenseSpots,
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: Colors.green, label: 'دخل'),
                SizedBox(width: 16),
                _LegendDot(color: Colors.red, label: 'مصروف'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 6, backgroundColor: color),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}
