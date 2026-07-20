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
import 'package:pocket_planner/features/accounts/models/financial_account.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _showBudgetForm(
    BuildContext context,
    WidgetRef ref, {
    BudgetCategory? budget,
    String? suggestedName,
  }) async {
    final month = ref.read(selectedBudgetMonthProvider);
    final accounts = ref.read(accountsProvider);
    final result = await showDialog<_BudgetFormValue>(
      context: context,
      builder: (_) => _BudgetFormDialog(
        budget: budget,
        accounts: accounts,
        suggestedName: suggestedName,
      ),
    );
    if (result == null) return;
    try {
      await ref
          .read(budgetAllocationsProvider.notifier)
          .saveAllocation(
            group: result.group,
            month: month,
            amountSen: result.amountSen,
            name: result.name,
            allocationId: budget?.allocation.id,
            accountId: result.accountId,
            savingsPocket: result.savingsPocket,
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
    final totalSen = budgets.fold<int>(0, (sum, item) => sum + item.budgetSen);
    final accounts = ref.watch(accountsProvider);
    final canAdd = accounts.isNotEmpty;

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
                    'Detailed monthly plan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRinggit(totalSen / 100),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          totalSen == 0
                              ? 'Add an envelope to begin'
                              : '${budgets.length} planned envelopes',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      if (totalSen > 0)
                        Text(
                          '${budgets.map((item) => item.allocation.accountId).whereType<String>().toSet().length} funding accounts',
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Quick envelopes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final name in _suggestedEnvelopes)
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 17),
                    label: Text(name),
                    onPressed: () =>
                        _showBudgetForm(context, ref, suggestedName: name),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Money envelopes',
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
                      message:
                          'Create category budgets to monitor your monthly limits.',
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
                        fundingLabel: _fundingLabel(budgets[index], accounts),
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
                  onPressed: ref
                      .read(selectedBudgetMonthProvider.notifier)
                      .current,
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
  const _BudgetFormValue(
    this.name,
    this.group,
    this.amountSen,
    this.accountId,
    this.savingsPocket,
  );
  final String name;
  final SpendingGroup group;
  final int amountSen;
  final String accountId;
  final String? savingsPocket;
}

class _BudgetFormDialog extends StatefulWidget {
  const _BudgetFormDialog({
    required this.accounts,
    this.suggestedName,
    this.budget,
  });
  final BudgetCategory? budget;
  final List<FinancialAccount> accounts;
  final String? suggestedName;

  @override
  State<_BudgetFormDialog> createState() => _BudgetFormDialogState();
}

class _BudgetFormDialogState extends State<_BudgetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _pocket = TextEditingController();
  late SpendingGroup _group;
  late String _accountId;

  @override
  void initState() {
    super.initState();
    final budget = widget.budget;
    _group = budget?.group ?? SpendingGroup.needs;
    _accountId = budget?.allocation.accountId ?? widget.accounts.first.id;
    _name.text = budget?.name ?? widget.suggestedName ?? '';
    if (budget != null) {
      _amount.text = budget.budget.toStringAsFixed(2);
      _pocket.text = budget.allocation.savingsPocket ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _pocket.dispose();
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
    Navigator.pop(
      context,
      _BudgetFormValue(
        _name.text.trim(),
        _group,
        _parseSen(_amount.text)!,
        _accountId,
        _pocket.text.trim().isEmpty ? null : _pocket.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.budget == null ? 'Add monthly budget' : 'Edit monthly budget',
    ),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Envelope name',
                hintText: 'Food, Petrol, Rent, Emergency Fund',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Enter an envelope name.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<SpendingGroup>(
              initialValue: _group,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: SpendingGroup.values
                  .map(
                    (group) => DropdownMenuItem(
                      value: group,
                      child: Text(group.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _group = value!),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Monthly limit',
                prefixText: 'RM ',
                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
              ),
              validator: (value) => _parseSen(value ?? '') == null
                  ? 'Enter an amount above RM 0.00 (max 2 decimals).'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _accountId,
              decoration: const InputDecoration(
                labelText: 'Stored in account',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              items: [
                for (final account in widget.accounts)
                  DropdownMenuItem(
                    value: account.id,
                    child: Text(account.name),
                  ),
              ],
              onChanged: (value) => setState(() => _accountId = value!),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _pocket,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Tabung / pocket name (optional)',
                hintText: 'Example: Maybank Car Maintenance',
                prefixIcon: Icon(Icons.savings_outlined),
              ),
            ),
          ],
        ),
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

String _fundingLabel(BudgetCategory budget, List<FinancialAccount> accounts) {
  final account = accounts
      .where((item) => item.id == budget.allocation.accountId)
      .firstOrNull;
  final accountName = account?.name ?? 'Account not selected';
  final pocket = budget.allocation.savingsPocket;
  return pocket == null ? accountName : '$accountName • $pocket';
}

const _suggestedEnvelopes = <String>[
  'Food',
  'Petrol',
  'Rent',
  'Entertainment',
  'Wants',
  'Wants Savings',
  'Emergency Fund',
  'Vehicle Maintenance',
];
