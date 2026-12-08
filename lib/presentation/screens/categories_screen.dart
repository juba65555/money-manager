import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/category_model.dart';
import '../providers/categories_provider.dart';

/// شاشة التصنيفات — الخطوة 4
/// تصنيفات جاهزة + إضافة تصنيف مخصص بأيقونة ولون
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  Future<void> _showCategoryDialog(
    BuildContext context, {
    Category? existing,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    String type = existing?.type ?? 'expense';
    String icon = existing?.icon ?? 'restaurant';
    int color = existing?.color ?? Category.availableColors[1];

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'إضافة تصنيف' : 'تعديل تصنيف'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم التصنيف'),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'income', label: Text('دخل')),
                    ButtonSegment(value: 'expense', label: Text('مصروف')),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => setState(() => type = s.first),
                ),
                const SizedBox(height: 16),
                const Text('الأيقونة'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: Category.availableIcons.entries.map((e) {
                    return ChoiceChip(
                      label: Icon(e.value, size: 20),
                      selected: icon == e.key,
                      onSelected: (_) => setState(() => icon = e.key),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('اللون'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: Category.availableColors.map((c) {
                    return GestureDetector(
                      onTap: () => setState(() => color = c),
                      child: CircleAvatar(
                        backgroundColor: Color(c),
                        radius: 18,
                        child: color == c
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 18)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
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
    final name = nameController.text.trim();
    if (name.isEmpty) return;

    final provider = context.read<CategoriesProvider>();
    if (existing == null) {
      await provider.addCategory(
        Category(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          type: type,
          icon: icon,
          color: color,
        ),
      );
    } else {
      await provider.updateCategory(
        existing.copyWith(name: name, type: type, icon: icon, color: color),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoriesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('التصنيفات'), centerTitle: true),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: provider.categories.length,
              itemBuilder: (context, index) {
                final c = provider.categories[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: c.colorValue.withOpacity(0.15),
                    child: Icon(c.iconData, color: c.colorValue),
                  ),
                  title: Text(c.name),
                  subtitle: Text(c.type == 'income' ? 'دخل' : 'مصروف'),
                  trailing: const Icon(Icons.edit, size: 20),
                  onTap: () => _showCategoryDialog(context, existing: c),
                  onLongPress: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('حذف التصنيف'),
                        content:
                            Text('هل أنت متأكد من حذف تصنيف "${c.name}"؟'),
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
                          .read<CategoriesProvider>()
                          .deleteCategory(c.id);
                    }
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(context),
        tooltip: 'إضافة تصنيف',
        child: const Icon(Icons.add),
      ),
    );
  }
}
