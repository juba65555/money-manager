import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/transaction_model.dart';
import '../providers/accounts_provider.dart';
import '../providers/categories_provider.dart';
import '../providers/transactions_provider.dart';

/// شاشة إضافة / تعديل معاملة — الخطوة 2
/// إذا تم تمرير `existing` فهي في وضع التعديل، وإلا فهي إضافة جديدة.
class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? existing;
  const AddTransactionScreen({super.key, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  String _category = 'طعام';
  String _account = 'نقدي';
  DateTime _date = DateTime.now();

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _type = e.type;
      _titleController.text = e.title;
      _amountController.text = e.amount.toStringAsFixed(0);
      _category = e.category;
      _account = e.account;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // التصنيفات والحسابات الآن من قاعدة البيانات (الخطوة 4)
  // وليست قوائم ثابتة
  List<String> _categories(BuildContext context) {
    final catProvider = context.read<CategoriesProvider>();
    if (_type == TransactionType.income) {
      return catProvider.incomeCategoryNames();
    }
    return catProvider.expenseCategoryNames();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);
    final provider = context.read<TransactionsProvider>();

    if (isEdit) {
      await provider.updateTransaction(
        AppTransaction(
          id: widget.existing!.id,
          title: _titleController.text.trim(),
          category: _category,
          account: _account,
          amount: amount,
          type: _type,
          date: _date,
        ),
      );
    } else {
      await provider.addTransaction(
        AppTransaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text.trim(),
          category: _category,
          account: _account,
          amount: amount,
          type: _type,
          date: _date,
        ),
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEdit ? 'تم تعديل المعاملة' : 'تمت إضافة المعاملة')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories(context);
    // إذا كان التصنيف الحالي غير موجود في القائمة الجديدة، اختر أول واحد
    final categoryValue =
        categories.contains(_category) ? _category : categories.first;
    final accounts = context.watch<AccountsProvider>().accountNames;
    final accountValue =
        accounts.contains(_account) ? _account : accounts.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل معاملة' : 'إضافة معاملة'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // نوع المعاملة: دخل / مصروف / تحويل
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(value: TransactionType.income, label: Text('دخل')),
                  ButtonSegment(value: TransactionType.expense, label: Text('مصروف')),
                  ButtonSegment(value: TransactionType.transfer, label: Text('تحويل')),
                ],
                selected: {_type},
                onSelectionChanged: (s) {
                  setState(() {
                    _type = s.first;
                    // إعادة ضبط التصنيف حسب النوع
                    _category = _categories(context).first;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  if (n == null || n <= 0) return 'أدخل مبلغاً صحيحاً أكبر من صفر';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'الوصف (مثال: تسوق أسبوعي)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'أدخل وصفاً للمعاملة' : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: categoryValue,
                decoration: const InputDecoration(
                  labelText: 'التصنيف',
                  border: OutlineInputBorder(),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: accountValue,
                decoration: const InputDecoration(
                  labelText: 'الحساب',
                  border: OutlineInputBorder(),
                ),
                items: accounts
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: (v) => setState(() => _account = v!),
              ),
              const SizedBox(height: 16),

              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text('التاريخ: ${DateFormat('d/M/yyyy', 'ar').format(_date)}'),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    locale: const Locale('ar'),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isEdit ? 'حفظ التعديل' : 'إضافة المعاملة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
