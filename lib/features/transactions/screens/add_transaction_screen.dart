import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _account = TextEditingController();
  TransactionKind _kind = TransactionKind.expense;
  SpendingGroup _spendingGroup = SpendingGroup.needs;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _account.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (value != null) setState(() => _date = value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await ref
        .read(transactionsProvider.notifier)
        .add(
          title: _title.text,
          account: _account.text,
          amount: double.parse(_amount.text.replaceAll(',', '')),
          kind: _kind,
          spendingGroup: _spendingGroup,
          date: _date,
        );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction saved.')));
      context.go('/transactions');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            110,
          ),
          children: [
            Text(
              'Add Transaction',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Record a financial activity.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.xl),
            FinanceCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<TransactionKind>(
                      segments: const [
                        ButtonSegment(
                          value: TransactionKind.expense,
                          label: Text('Expense'),
                          icon: Icon(Icons.north_rounded),
                        ),
                        ButtonSegment(
                          value: TransactionKind.income,
                          label: Text('Income'),
                          icon: Icon(Icons.south_rounded),
                        ),
                      ],
                      selected: {_kind},
                      onSelectionChanged: (value) =>
                          setState(() => _kind = value.first),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (_kind != TransactionKind.income) ...[
                      DropdownButtonFormField<SpendingGroup>(
                        initialValue: _spendingGroup,
                        decoration: const InputDecoration(
                          labelText: 'Spending group',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: SpendingGroup.values
                            .map(
                              (group) => DropdownMenuItem(
                                value: group,
                                child: Text(_groupLabel(group)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _spendingGroup = value!),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TextFormField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: 'RM ',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (value) {
                        final number = double.tryParse(
                          (value ?? '').replaceAll(',', ''),
                        );
                        return number == null || number <= 0
                            ? 'Enter an amount greater than zero.'
                            : null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? 'Enter a description.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _account,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Account',
                        prefixIcon: Icon(Icons.account_balance_outlined),
                      ),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? 'Enter an account.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_today_outlined),
                        title: const Text('Date'),
                        subtitle: Text(DateFormat('d MMMM yyyy').format(_date)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save transaction'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _groupLabel(SpendingGroup group) => switch (group) {
  SpendingGroup.needs => 'Needs',
  SpendingGroup.wants => 'Wants',
  SpendingGroup.savings => 'Savings',
  SpendingGroup.investments => 'Investments',
};
