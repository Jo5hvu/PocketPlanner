import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/monthly_plan/models/monthly_money_plan.dart';
import 'package:pocket_planner/features/monthly_plan/providers/monthly_plan_provider.dart';
import 'package:pocket_planner/features/monthly_plan/providers/money_sync_provider.dart';

class MonthlyPlanScreen extends ConsumerStatefulWidget {
  const MonthlyPlanScreen({super.key});
  @override
  ConsumerState<MonthlyPlanScreen> createState() => _MonthlyPlanScreenState();
}

class _MonthlyPlanScreenState extends ConsumerState<MonthlyPlanScreen> {
  final _salary = TextEditingController();
  final _sideIncome = TextEditingController();
  final _allowances = TextEditingController();
  final _allocations = <String, TextEditingController>{};
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final plan = ref.read(currentMonthlyPlanProvider);
    _salary.text = _displayInput(plan.salarySen);
    _sideIncome.text = _displayInput(plan.sideIncomeSen);
    _allowances.text = _displayInput(plan.allowancesSen);
    for (final account in ref.read(accountsProvider)) {
      _allocations[account.id] = TextEditingController(
        text: _displayInput(plan.accountAllocationsSen[account.id] ?? 0),
      );
    }
  }

  String _displayInput(int sen) =>
      sen == 0 ? '' : (sen / 100).toStringAsFixed(2);

  int? _parseSen(String input) {
    final value = input.replaceAll(',', '').trim();
    if (value.isEmpty) return 0;
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value)) return null;
    final parts = value.split('.');
    return int.parse(parts.first) * 100 +
        int.parse(parts.length == 1 ? '0' : parts.last.padRight(2, '0'));
  }

  Future<void> _save() async {
    final salary = _parseSen(_salary.text);
    final sideIncome = _parseSen(_sideIncome.text);
    final allowances = _parseSen(_allowances.text);
    final allocationValues = <String, int>{};
    for (final entry in _allocations.entries) {
      final amount = _parseSen(entry.value.text);
      if (amount == null) {
        return _invalid();
      }
      allocationValues[entry.key] = amount;
    }
    if (salary == null || sideIncome == null || allowances == null) {
      return _invalid();
    }
    final plan = MonthlyMoneyPlan(
      month: DateTime.now(),
      salarySen: salary,
      sideIncomeSen: sideIncome,
      allowancesSen: allowances,
      accountAllocationsSen: allocationValues,
    );
    if (plan.totalAllocatedSen > plan.totalIncomeSen) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Account allocations cannot exceed this month\'s income.',
          ),
        ),
      );
      return;
    }
    await ref.read(moneySyncProvider).savePlanAndBalances(plan);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Monthly allocation saved.')),
      );
    }
  }

  void _invalid() => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Enter valid RM amounts with no more than two decimal places.',
      ),
    ),
  );

  @override
  void dispose() {
    _salary.dispose();
    _sideIncome.dispose();
    _allowances.dispose();
    for (final controller in _allocations.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    final plan = ref.watch(currentMonthlyPlanProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('${DateFormat.MMMM().format(DateTime.now())} money plan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          100,
        ),
        children: [
          Text('Monthly income', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          _moneyField(_salary, 'Salary', Icons.work_outline),
          const SizedBox(height: AppSpacing.sm),
          _moneyField(_sideIncome, 'Side income', Icons.add_business_outlined),
          const SizedBox(height: AppSpacing.sm),
          _moneyField(_allowances, 'Allowances', Icons.card_giftcard_outlined),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Divide into accounts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Plan where this month\'s income should go. Your current account balances are managed separately.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final account in accounts) ...[
            _moneyField(
              _allocations.putIfAbsent(account.id, TextEditingController.new),
              account.name,
              Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  _summaryRow(
                    'Income',
                    formatRinggit(plan.totalIncomeSen / 100),
                  ),
                  _summaryRow(
                    'Allocated',
                    formatRinggit(plan.totalAllocatedSen / 100),
                  ),
                  _summaryRow(
                    'Still to allocate',
                    formatRinggit(plan.unallocatedSen / 100),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Save monthly plan'),
          ),
        ],
      ),
    );
  }

  Widget _moneyField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      prefixText: 'RM ',
      prefixIcon: Icon(icon),
    ),
  );
  Widget _summaryRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
