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
  String? _toAccount;
  DateTime _date = DateTime.now();

  bool get isEdit => widget.existing != null;

  /// نص مبلغ بلا كسور زائدة، وبلا فقدان للكسور:
  /// قبل الإصلاح كان toStringAsFixed(0) يضيّع الكسور عند التعديل (10.5 ← 10 أو 11)
  static String _amountText(double amount) {
    return amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toString();
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _type = e.type;
      _titleController.text = e.title;
      _amountController.text = _amountText(e.amount);
      _category = e.category;
      _account = e.account;
      _toAccount = e.toAccount;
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
    if (_type == TransactionType.transfer) {
      // التحويل ليس له تصنيف مصروف: نعرض كل التصنيفات ولا نفرض «طعام»
      return catProvider.categories.map((c) => c.name).toList();
    }
    return catProvider.expenseCategoryNames();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);
    final provider = context.read<TransactionsProvider>();
    // القيم المعروضة في القوائم قد تختلف عن حقول الحالة (_category و _toAccount)
    // لو لم يلمسها المستخدم (مثلاً التصنيف الافتراضي «طعام» غير موجود في
    // قائمة الدخل) — قبل الإصلاح كان يُحفظ التصنيف الغلط. نستخدم نفس
    // منطق الاحتياطي المستخدم في build.
    final categories = _categories(context);
    if (categories.isEmpty) return;
    final category =
        categories.contains(_category) ? _category : categories.first;
    // نفس منطق الاحتياطي للحساب: لو حُذف الحساب المختار والشاشة مفتوحة
    final allAccounts = context.read<AccountsProvider>().accountNames;
    if (allAccounts.isEmpty) return;
    final account =
        allAccounts.contains(_account) ? _account : allAccounts.first;
    String? dest;
    if (_type == TransactionType.transfer) {
      final options = allAccounts.where((a) => a != account).toList();
      dest = options.contains(_toAccount)
          ? _toAccount
          : (options.isNotEmpty ? options.first : null);
      if (dest == null) return; // لا يوجد حساب وجهة للتحويل إليه
    }
    // SnackBar يجب التقاطه قبل إغلاق الشاشة: بعد pop يصبح context غير فعّال
    // واستدعاء ScaffoldMessenger.of(context) حينها قد يرمي استثناءً
    final messenger = ScaffoldMessenger.of(context);

    if (isEdit) {
      await provider.updateTransaction(
        AppTransaction(
          id: widget.existing!.id,
          title: _titleController.text.trim(),
          category: category,
          account: account,
          toAccount: dest,
          amount: amount,
          type: _type,
          date: _date,
        ),
      );
    } else {
      await provider.addTransaction(
        AppTransaction(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: _titleController.text.trim(),
          category: category,
          account: account,
          toAccount: dest,
          amount: amount,
          type: _type,
          date: _date,
        ),
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(content: Text(isEdit ? 'تم تعديل المعاملة' : 'تمت إضافة المعاملة')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories(context);
    final accounts = context.watch<AccountsProvider>().accountNames;

    // القوائم تُحمَّل من قاعدة البيانات بشكل غير متزامن؛
    // قبل الإصلاح كان categories.first / accounts.first يرميان استثناءً
    // ويسقطان التطبيق لو فُتحت الشاشة قبل اكتمال التحميل
    if (categories.isEmpty || accounts.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(isEdit ? 'تعديل معاملة' : 'إضافة معاملة'),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // إذا كان التصنيف الحالي غير موجود في القائمة الجديدة، اختر أول واحد
    final categoryValue =
        categories.contains(_category) ? _category : categories.first;
    final accountValue =
        accounts.contains(_account) ? _account : accounts.first;
    // حساب الوجهة للتحويل: أي حساب آخر غير المصدر
    final toAccountOptions =
        accounts.where((a) => a != accountValue).toList();
    final toAccountValue = toAccountOptions.contains(_toAccount)
        ? _toAccount
        : (toAccountOptions.isNotEmpty ? toAccountOptions.first : null);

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
                    final list = _categories(context);
                    if (list.isNotEmpty) _category = list.first;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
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

              // التحويل يحتاج حساب وجهة — قبل الإصلاح لم يكن موجوداً أصلاً،
              // فكان التحويل يُسجَّل بلا وجهة ويُتجاهل في الأرصدة
              if (_type == TransactionType.transfer && toAccountValue != null)
                DropdownButtonFormField<String>(
                  value: toAccountValue,
                  decoration: const InputDecoration(
                    labelText: 'إلى حساب',
                    border: OutlineInputBorder(),
                  ),
                  items: toAccountOptions
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) => setState(() => _toAccount = v),
                ),
              if (_type == TransactionType.transfer && toAccountValue == null)
                const Text(
                  'أضف حساباً آخر أولاً لتتمكن من التحويل إليه',
                  style: TextStyle(color: Colors.red),
                ),
              if (_type == TransactionType.transfer)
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
                  onPressed: _type == TransactionType.transfer &&
                          toAccountValue == null
                      ? null
                      : _save,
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
