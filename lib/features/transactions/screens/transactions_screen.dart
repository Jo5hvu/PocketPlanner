import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:pocket_planner/features/transactions/widgets/transaction_tile.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(filteredTransactionsProvider);
    final selected = ref.watch(transactionFilterProvider);
    final totals = ref.watch(transactionTotalsProvider);
    const filters = <(String, TransactionKind?)>[
      ('All', null),
      ('Income', TransactionKind.income),
      ('Expense', TransactionKind.expense),
      ('Transfer', TransactionKind.transfer),
    ];
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                110,
              ),
              sliver: SliverList.list(
                children: [
                  Text(
                    'Transactions',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final filter in filters)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.xs,
                            ),
                            child: ChoiceChip(
                              label: Text(filter.$1),
                              selected: selected == filter.$2,
                              onSelected: (_) => ref
                                  .read(transactionFilterProvider.notifier)
                                  .select(filter.$2),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(DateTime.now()),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down_rounded),
                      const Spacer(),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FinanceCard(
                    child: items.isEmpty
                        ? const Text('No transactions')
                        : Column(
                            children: [
                              for (final item in items)
                                Dismissible(
                                  key: ValueKey(
                                    '${item.id}-${item.title}-${item.date}',
                                  ),
                                  direction: DismissDirection.endToStart,
                                  confirmDismiss: (_) => showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete transaction?'),
                                      content: Text(
                                        'Remove ${item.title} from your records?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  onDismissed: (_) => ref
                                      .read(transactionsProvider.notifier)
                                      .remove(item),
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(
                                      right: AppSpacing.lg,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.expense,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.md,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  child: TransactionTile(transaction: item),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FinanceCard(
                    child: Row(
                      children: [
                        _Total(
                          label: 'Total Income',
                          value: formatRinggit(totals.income),
                          color: AppColors.income,
                        ),
                        Container(
                          width: 1,
                          height: 44,
                          color: AppColors.border,
                        ),
                        _Total(
                          label: 'Total Expenses',
                          value: formatRinggit(totals.expenses),
                          color: AppColors.expense,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 5),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: color),
          ),
        ],
      ),
    ),
  );
}
