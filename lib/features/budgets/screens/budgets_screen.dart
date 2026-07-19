import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/budgets/widgets/budget_progress_tile.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _showBudgetForm(
    BuildContext context,
    WidgetRef ref, {
    BudgetCategory? budget,
  }) async {
    final month = ref.read(selectedBudgetMonthProvider);
    final usedGroups = ref
        .read(budgetsProvider)
        .where((item) => item.group != budget?.group)
        .map((item) => item.group)
        .toSet();
    final result = await showDialog<_BudgetFormValue>(
      context: context,
      builder: (_) => _BudgetFormDialog(
        budget: budget,
        unavailableGroups: usedGroups,
      ),
    );
    if (result == null) return;
    try {
      await ref.read(budgetAllocationsProvider.notifier).saveAllocation(
        group: result.group,
        month: month,
        amountSen: result.amountSen,
      );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this budget.')),
        );
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    BudgetCategory budget,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete budget?'),
        content: Text(
          'Remove the ${budget.name} allocation for this month? Your transactions will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(budgetAllocationsProvider.notifier)
          .remove(budget.allocation);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetsProvider);
    final month = ref.watch(selectedBudgetMonthProvider);
    final spentSen = budgets.fold<int>(0, (sum, item) => sum + item.spentSen);
    final totalSen = budgets.fold<int>(0, (sum, item) => sum + item.budgetSen);
    final remainingSen = totalSen - spentSen;
    final progress = totalSen == 0
        ? 0.0
        : (spentSen / totalSen).clamp(0, 1).toDouble();
    final canAdd = budgets.length < SpendingGroup.values.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      floatingActionButton: canAdd
          ? FloatingActionButton.extended(
              onPressed: () => _showBudgetForm(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add budget'),
            )
          : null,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            100,
          ),
          children: [
            _MonthSelector(month: month),
            const SizedBox(height: AppSpacing.md),
            FinanceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overall Budget',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRinggit(spentSen / 100),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Flexible(
                        child: Text(
                          ' / ${formatRinggit(totalSen / 100)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    color: remainingSen < 0 ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          totalSen == 0
                              ? 'Add an allocation to begin'
                              : '${(spentSen / totalSen * 100).round()}% used',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      if (totalSen > 0)
                        Text(
                          remainingSen >= 0
                              ? '${formatRinggit(remainingSen / 100)} left'
                              : '${formatRinggit(remainingSen.abs() / 100)} over',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: remainingSen < 0 ? Theme.of(context).colorScheme.error : null,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'By Category',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (canAdd)
                  FilledButton.tonalIcon(
                    onPressed: () => _showBudgetForm(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (budgets.isEmpty)
              FinanceCard(
                child: Column(
                  children: [
                    const EmptyState(
                      title: 'No budget created',
                      message: 'Create category budgets to monitor your monthly limits.',
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                    FilledButton.icon(
                      onPressed: () => _showBudgetForm(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create your first budget'),
                    ),
                  ],
                ),
              )
            else
              FinanceCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  children: [
                    for (var index = 0; index < budgets.length; index++) ...[
                      BudgetProgressTile(
                        budget: budgets[index],
                        onEdit: () => _showBudgetForm(
                          context,
                          ref,
                          budget: budgets[index],
                        ),
                        onDelete: () => _delete(context, ref, budgets[index]),
                      ),
                      if (index < budgets.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthSelector extends ConsumerWidget {
  const _MonthSelector({required this.month});
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = monthOnly(DateTime.now());
    final isCurrentMonth = month == now;
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: ref.read(selectedBudgetMonthProvider.notifier).previous,
          icon: const Icon(Icons.chevron_left_rounded),
          tooltip: 'Previous month',
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                DateFormat('MMMM yyyy').format(month),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (!isCurrentMonth)
                TextButton(
                  onPressed: ref.read(selectedBudgetMonthProvider.notifier).current,
                  child: const Text('Back to this month'),
                ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: ref.read(selectedBudgetMonthProvider.notifier).next,
          icon: const Icon(Icons.chevron_right_rounded),
          tooltip: 'Next month',
        ),
      ],
    );
  }
}

class _BudgetFormValue {
  const _BudgetFormValue(this.group, this.amountSen);
  final SpendingGroup group;
  final int amountSen;
}

class _BudgetFormDialog extends StatefulWidget {
  const _BudgetFormDialog({
    required this.unavailableGroups,
    this.budget,
  });
  final BudgetCategory? budget;
  final Set<SpendingGroup> unavailableGroups;

  @override
  State<_BudgetFormDialog> createState() => _BudgetFormDialogState();
}

class _BudgetFormDialogState extends State<_BudgetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late SpendingGroup _group;

  @override
  void initState() {
    super.initState();
    final budget = widget.budget;
    _group = budget?.group ?? SpendingGroup.values.firstWhere(
      (group) => !widget.unavailableGroups.contains(group),
    );
    if (budget != null) _amount.text = budget.budget.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int? _parseSen(String input) {
    final normalized = input.replaceAll(',', '').trim();
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
    final parts = normalized.split('.');
    final ringgit = int.tryParse(parts.first);
    if (ringgit == null) return null;
    final fraction = parts.length == 1 ? '00' : parts.last.padRight(2, '0');
    final sen = ringgit * 100 + int.parse(fraction);
    return sen > 0 ? sen : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _BudgetFormValue(_group, _parseSen(_amount.text)!));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.budget == null ? 'Add monthly budget' : 'Edit monthly budget'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<SpendingGroup>(
            initialValue: _group,
            decoration: const InputDecoration(
              labelText: 'Category',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: SpendingGroup.values
                .where((group) => !widget.unavailableGroups.contains(group))
                .map((group) => DropdownMenuItem(
                      value: group,
                      child: Text(group.label),
                    ))
                .toList(),
            onChanged: widget.budget == null
                ? (value) => setState(() => _group = value!)
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monthly limit',
              prefixText: 'RM ',
              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            ),
            validator: (value) => _parseSen(value ?? '') == null
                ? 'Enter an amount above RM 0.00 (max 2 decimals).'
                : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Save budget')),
    ],
  );
}
