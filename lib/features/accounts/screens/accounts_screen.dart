import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/features/accounts/models/financial_account.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/accounts/widgets/account_card.dart';
import 'package:pocket_planner/features/monthly_plan/providers/money_sync_provider.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My money'),
        actions: [
          IconButton(
            onPressed: () => _showAccountForm(context, ref),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add account',
          ),
        ],
      ),
      body: accounts.isEmpty
          ? Center(
              child: FilledButton.icon(
                onPressed: () => _showAccountForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Add your first account'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                110,
              ),
              children: [
                Text(
                  'Update balances whenever it suits you. No transaction logging needed.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final type in FinancialAccountType.values) ...[
                  Text(
                    type.label,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final account in accounts.where(
                    (item) => item.type == type,
                  ))
                    AccountCard(
                      account: account,
                      onTap: () =>
                          _showAccountForm(context, ref, account: account),
                    ),
                  if (!accounts.any((item) => item.type == type))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text('No ${type.label.toLowerCase()} yet.'),
                    ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAccountForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add account'),
      ),
    );
  }
}

Future<void> _showAccountForm(
  BuildContext context,
  WidgetRef ref, {
  FinancialAccount? account,
}) async {
  final name = TextEditingController(text: account?.name);
  final balance = TextEditingController(
    text: account == null ? '' : (account.balanceSen / 100).toStringAsFixed(2),
  );
  var type = account?.type ?? FinancialAccountType.bank;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                account == null ? 'Add account' : 'Update account',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Account name',
                  hintText: 'Example: RYT',
                ),
              ),
              DropdownButtonFormField<FinancialAccountType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Account type'),
                items: [
                  for (final value in FinancialAccountType.values)
                    DropdownMenuItem(value: value, child: Text(value.label)),
                ],
                onChanged: (value) => setState(() => type = value ?? type),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: balance,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Current balance / value',
                  prefixText: 'RM ',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () async {
                  final parsed = num.tryParse(balance.text.trim());
                  if (name.text.trim().isEmpty ||
                      parsed == null ||
                      !parsed.isFinite ||
                      parsed < 0) {
                    ScaffoldMessenger.of(sheetContext).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Enter a name and a valid non-negative balance.',
                        ),
                      ),
                    );
                    return;
                  }
                  final sen = (parsed * 100).round();
                  if (account == null) {
                    await ref
                        .read(accountsProvider.notifier)
                        .add(name: name.text, type: type, balanceSen: sen);
                  } else {
                    await ref
                        .read(accountsProvider.notifier)
                        .update(
                          account.copyWith(
                            name: name.text.trim(),
                            type: type,
                            balanceSen: sen,
                          ),
                        );
                  }
                  final savedAccount =
                      account ?? ref.read(accountsProvider).last;
                  await ref
                      .read(moneySyncProvider)
                      .syncAccountToCurrentPlan(savedAccount);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
                child: Text(account == null ? 'Add account' : 'Save balance'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
