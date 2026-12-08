import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/account_model.dart';
import '../providers/accounts_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/transactions_provider.dart';

/// شاشة الحسابات — الخطوة 4
/// تعرض كل حساب ورصيده الحالي، مع إضافة/تعديل/حذف
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  String _format(double amount, String symbol) {
    final f = NumberFormat('#,##0', 'ar');
    return '${f.format(amount)} $symbol';
  }

  Future<void> _showAccountDialog(
    BuildContext context, {
    Account? existing,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    // بلا فقدان للكسور: قبل الإصلاح كان toStringAsFixed(0) يضيّعها عند التعديل
    final balanceController = TextEditingController(
      text: existing == null
          ? '0'
          : (existing.initialBalance % 1 == 0
              ? existing.initialBalance.toStringAsFixed(0)
              : existing.initialBalance.toString()),
    );
    String type = existing?.type ?? 'cash';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'إضافة حساب' : 'تعديل حساب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'اسم الحساب'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: balanceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الرصيد الافتتاحي'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(labelText: 'نوع الحساب'),
              items: const [
                DropdownMenuItem(value: 'cash', child: Text('نقدي')),
                DropdownMenuItem(value: 'card', child: Text('بطاقة بنكية')),
                DropdownMenuItem(value: 'wallet', child: Text('محفظة إلكترونية')),
              ],
              onChanged: (v) => type = v!,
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
    );

    if (saved != true || !context.mounted) return;
    final name = nameController.text.trim();
    if (name.isEmpty) return;
    final balance = double.tryParse(balanceController.text) ?? 0;

    final provider = context.read<AccountsProvider>();
    if (existing == null) {
      await provider.addAccount(
        Account(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          type: type,
          initialBalance: balance,
        ),
      );
    } else {
      await provider.updateAccount(
        existing.copyWith(name: name, type: type, initialBalance: balance),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsProvider = context.watch<AccountsProvider>();
    final currencySymbol = context.watch<SettingsProvider>().currencySymbol;
    final transactions = context.watch<TransactionsProvider>().transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('الحسابات'), centerTitle: true),
      body: accountsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: accountsProvider.accounts.length,
              itemBuilder: (context, index) {
                final a = accountsProvider.accounts[index];
                final balance =
                    accountsProvider.currentBalance(a.name, transactions);
                return ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      a.type == 'card'
                          ? Icons.credit_card
                          : a.type == 'wallet'
                              ? Icons.account_balance_wallet
                              : Icons.money,
                    ),
                  ),
                  title: Text(a.name),
                  subtitle: Text(
                    a.type == 'card'
                        ? 'بطاقة بنكية'
                        : a.type == 'wallet'
                            ? 'محفظة إلكترونية'
                            : 'نقدي',
                  ),
                  trailing: Text(
                    _format(balance, currencySymbol),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: balance < 0 ? Colors.red : null,
                    ),
                  ),
                  onTap: () => _showAccountDialog(context, existing: a),
                  onLongPress: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('حذف الحساب'),
                        content: Text('هل أنت متأكد من حذف حساب "${a.name}"؟'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('حذف',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      await context
                          .read<AccountsProvider>()
                          .deleteAccount(a.id);
                    }
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAccountDialog(context),
        tooltip: 'إضافة حساب',
        child: const Icon(Icons.add),
      ),
    );
  }
}
