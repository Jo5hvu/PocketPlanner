import 'package:flutter/material.dart';
import 'package:pocket_planner/features/categories/models/financial_category.dart';

class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({required this.categories, this.category, super.key});
  final List<FinancialCategory> categories;
  final FinancialCategory? category;
  @override State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _limit;
  late final TextEditingController _target;
  late CategoryType _type;
  late String _icon;
  late String _color;
  String? _parent;

  @override void initState() {
    super.initState(); final item = widget.category;
    _name = TextEditingController(text: item?.name ?? '');
    _limit = TextEditingController(text: item?.monthlyLimitSen == null ? '' : (item!.monthlyLimitSen! / 100).toStringAsFixed(2));
    _target = TextEditingController(text: item?.targetAmountSen == null ? '' : (item!.targetAmountSen! / 100).toStringAsFixed(2));
    _type = item?.type ?? CategoryType.expense; _icon = item?.icon ?? 'category';
    _color = item?.colorHex ?? categoryColors.first; _parent = item?.parentCategoryId;
  }
  @override void dispose() { _name.dispose(); _limit.dispose(); _target.dispose(); super.dispose(); }
  int? _sen(String value) => value.trim().isEmpty ? null : (double.parse(value.replaceAll(',', '')) * 100).round();
  String? _moneyValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final amount = double.tryParse(value.replaceAll(',', ''));
    return amount == null || !amount.isFinite || amount < 0.01 ? 'Enter at least RM 0.01 or leave blank.' : null;
  }
  void _submit() {
    if (!_key.currentState!.validate()) return;
    final old = widget.category;
    Navigator.pop(context, FinancialCategory(
      id: old?.id ?? 'local-${DateTime.now().microsecondsSinceEpoch}', userId: old?.userId,
      name: _name.text.trim(), type: _type, icon: _icon, colorHex: _color,
      parentCategoryId: _parent, monthlyLimitSen: _sen(_limit.text), targetAmountSen: _sen(_target.text),
      sortOrder: old?.sortOrder ?? widget.categories.length, isArchived: old?.isArchived ?? false,
    ));
  }

  @override Widget build(BuildContext context) => SafeArea(child: Padding(
    padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
    child: Form(key: _key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: Text(widget.category == null ? 'New Category' : 'Edit Category', style: Theme.of(context).textTheme.headlineSmall)), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
      const SizedBox(height: 16),
      TextFormField(controller: _name, autofocus: widget.category == null, decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.label_outline)), validator: (v) => (v?.trim().isEmpty ?? true) ? 'Enter a category name.' : v!.trim().length > 80 ? 'Use 80 characters or fewer.' : null),
      const SizedBox(height: 12),
      DropdownButtonFormField(initialValue: _type, decoration: const InputDecoration(labelText: 'Type'), items: CategoryType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.label))).toList(), onChanged: (value) => setState(() { _type = value!; if (_parent != null && widget.categories.firstWhere((e) => e.id == _parent).type != value) _parent = null; })),
      const SizedBox(height: 12),
      DropdownButtonFormField<String?>(initialValue: _parent, decoration: const InputDecoration(labelText: 'Parent category (optional)'), items: [const DropdownMenuItem<String?>(value: null, child: Text('None')), ...widget.categories.where((e) => e.id != widget.category?.id && e.parentCategoryId == null && e.type == _type && !e.isArchived).map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))], onChanged: (value) => setState(() => _parent = value)),
      const SizedBox(height: 16), Text('Icon', style: Theme.of(context).textTheme.labelLarge),
      Wrap(spacing: 8, children: categoryIcons.entries.map((e) => IconButton.filledTonal(isSelected: _icon == e.key, onPressed: () => setState(() => _icon = e.key), icon: Icon(e.value))).toList()),
      const SizedBox(height: 12), Text('Colour', style: Theme.of(context).textTheme.labelLarge),
      Wrap(spacing: 10, children: categoryColors.map((value) => InkWell(onTap: () => setState(() => _color = value), borderRadius: BorderRadius.circular(24), child: Container(width: 38, height: 38, decoration: BoxDecoration(color: Color(int.parse(value.replaceFirst('#', '0xFF'))), shape: BoxShape.circle, border: _color == value ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3) : null), child: _color == value ? const Icon(Icons.check, color: Colors.white, size: 20) : null))).toList()),
      const SizedBox(height: 12),
      TextFormField(controller: _limit, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Monthly budget (optional)', prefixText: 'RM '), validator: _moneyValidator),
      const SizedBox(height: 12),
      TextFormField(controller: _target, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Financial target (optional)', prefixText: 'RM '), validator: _moneyValidator),
      const SizedBox(height: 20), FilledButton(onPressed: _submit, child: Text(widget.category == null ? 'Create category' : 'Save changes')),
    ]))),
  ));
}
