import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/goals/models/financial_goal.dart';
import 'package:pocket_planner/features/goals/providers/goals_provider.dart';
import 'package:pocket_planner/features/goals/widgets/goal_progress_card.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  Future<void> _showGoalForm(BuildContext context, WidgetRef ref, [FinancialGoal? goal]) async {
    final result = await showDialog<_GoalFormValue>(
      context: context,
      builder: (_) => _GoalFormDialog(goal: goal),
    );
    if (result == null) return;
    try {
      final notifier = ref.read(goalsProvider.notifier);
      if (goal == null) {
        await notifier.add(
          name: result.name,
          targetSen: result.targetSen,
          startingSen: result.startingSen,
          type: result.type,
          targetDate: result.targetDate,
        );
      } else {
        await notifier.update(
          goal: goal,
          name: result.name,
          targetSen: result.targetSen,
          type: result.type,
          targetDate: result.targetDate,
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save this goal.')));
      }
    }
  }

  Future<void> _addContribution(BuildContext context, WidgetRef ref, FinancialGoal goal) async {
    final amount = await showDialog<int>(context: context, builder: (_) => _ContributionDialog(goal: goal));
    if (amount == null) return;
    try {
      await ref.read(goalsProvider.notifier).contribute(goal, amount);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not add this deposit.')));
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, FinancialGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text('Remove “${goal.name}” and its saved progress?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) await ref.read(goalsProvider.notifier).remove(goal);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final active = goals.where((goal) => !goal.isCompleted).toList();
    final savedSen = goals.fold<int>(0, (sum, goal) => sum + goal.currentSen);
    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          onPressed: () => _showGoalForm(context, ref),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New goal'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 110),
          children: [
            Text('Financial Goals', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primary]),
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total saved toward goals', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(formatRinggit(savedSen / 100), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpacing.lg),
                Row(children: [
                  Expanded(child: _GoalMetric(value: '${active.length}', label: 'Active goals')),
                  Expanded(child: _GoalMetric(value: '${goals.length - active.length}', label: 'Completed')),
                ]),
              ]),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Your Goals', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            if (goals.isEmpty)
              FinanceCard(child: Column(children: [
                const EmptyState(title: 'No financial goals', message: 'Create your first goal to start tracking savings.', icon: Icons.flag_outlined),
                FilledButton.icon(onPressed: () => _showGoalForm(context, ref), icon: const Icon(Icons.add_rounded), label: const Text('Create your first goal')),
              ]))
            else
              for (final goal in goals)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: FinanceCard(
                    child: Column(children: [
                      GoalProgressCard(goal: goal),
                      const SizedBox(height: AppSpacing.sm),
                      Row(children: [
                        Expanded(child: FilledButton.tonalIcon(
                          onPressed: goal.isCompleted ? null : () => _addContribution(context, ref, goal),
                          icon: Icon(goal.isCompleted ? Icons.check_rounded : Icons.add_rounded),
                          label: Text(goal.isCompleted ? 'Completed' : 'Add savings'),
                        )),
                        PopupMenuButton<String>(
                          onSelected: (value) => value == 'edit' ? _showGoalForm(context, ref, goal) : _delete(context, ref, goal),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit goal')),
                            PopupMenuItem(value: 'delete', child: Text('Delete goal')),
                          ],
                        ),
                      ]),
                    ]),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _GoalMetric extends StatelessWidget {
  const _GoalMetric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]);
}

class _GoalFormValue {
  const _GoalFormValue(this.name, this.targetSen, this.startingSen, this.type, this.targetDate);
  final String name;
  final int targetSen;
  final int startingSen;
  final GoalType type;
  final DateTime? targetDate;
}

int? _parseSen(String input, {bool allowZero = false}) {
  final normalized = input.replaceAll(',', '').trim();
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
  final parts = normalized.split('.');
  final whole = int.tryParse(parts.first);
  if (whole == null) return null;
  final sen = whole * 100 + int.parse(parts.length == 1 ? '00' : parts.last.padRight(2, '0'));
  return (allowZero ? sen >= 0 : sen > 0) ? sen : null;
}

class _GoalFormDialog extends StatefulWidget {
  const _GoalFormDialog({this.goal});
  final FinancialGoal? goal;
  @override
  State<_GoalFormDialog> createState() => _GoalFormDialogState();
}

class _GoalFormDialogState extends State<_GoalFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _starting = TextEditingController(text: '0.00');
  GoalType _type = GoalType.emergencyFund;
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    if (goal != null) {
      _name.text = goal.name;
      _target.text = goal.target.toStringAsFixed(2);
      _starting.text = goal.current.toStringAsFixed(2);
      _type = goal.type;
      _date = goal.targetDate;
    }
  }

  @override
  void dispose() {
    _name.dispose(); _target.dispose(); _starting.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: _date ?? now.add(const Duration(days: 30)), firstDate: DateTime(now.year, now.month, now.day), lastDate: DateTime(now.year + 30));
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _GoalFormValue(_name.text.trim(), _parseSen(_target.text)!, widget.goal?.currentSen ?? _parseSen(_starting.text, allowZero: true)!, _type, _date));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.goal == null ? 'Create a financial goal' : 'Edit financial goal',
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
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Goal name',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Enter a goal name.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<GoalType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Goal type',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: GoalType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(type.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _type = value!),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _target,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Target amount',
                prefixText: 'RM ',
                prefixIcon: Icon(Icons.savings_outlined),
              ),
              validator: (value) => _parseSen(value ?? '') == null
                  ? 'Enter an amount above RM 0.00 (max 2 decimals).'
                  : null,
            ),
            if (widget.goal == null) ...[
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _starting,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Already saved',
                  prefixText: 'RM ',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                validator: (value) =>
                    _parseSen(value ?? '', allowZero: true) == null
                    ? 'Enter a valid amount (max 2 decimals).'
                    : null,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(
                _date == null
                    ? 'No target date'
                    : DateFormat.yMMMd().format(_date!),
              ),
              subtitle: const Text('Target date (optional)'),
              trailing: _date == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      onPressed: () => setState(() => _date = null),
                      icon: const Icon(Icons.close),
                    ),
              onTap: _pickDate,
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
      FilledButton(onPressed: _submit, child: const Text('Save goal')),
    ],
  );
}

class _ContributionDialog extends StatefulWidget {
  const _ContributionDialog({required this.goal});
  final FinancialGoal goal;
  @override
  State<_ContributionDialog> createState() => _ContributionDialogState();
}

class _ContributionDialogState extends State<_ContributionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  @override
  void dispose() { _amount.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add savings'),
    content: Form(key: _formKey, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.goal.name, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: AppSpacing.xs),
      Text('${formatRinggit(widget.goal.current)} saved of ${formatRinggit(widget.goal.target)}'),
      const SizedBox(height: AppSpacing.md),
      TextFormField(controller: _amount, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Deposit amount', prefixText: 'RM ', prefixIcon: Icon(Icons.add_card_outlined)), validator: (value) => _parseSen(value ?? '') == null ? 'Enter an amount above RM 0.00 (max 2 decimals).' : null),
    ])),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () { if (_formKey.currentState!.validate()) Navigator.pop(context, _parseSen(_amount.text)); }, child: const Text('Add'))],
  );
}
