import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/section_header.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/budgets/widgets/budget_progress_tile.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetsProvider);
    final spent = budgets.fold<double>(0, (sum, item) => sum + item.spent);
    final total = budgets.fold<double>(0, (sum, item) => sum + item.budget);
    final progress = total == 0 ? 0.0 : (spent / total).clamp(0, 1).toDouble();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(DateFormat('MMMM yyyy').format(DateTime.now())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xxl,
          ),
          children: [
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
                        formatRinggit(spent),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        ' / ${formatRinggit(total)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    color: AppColors.primary,
                    backgroundColor: AppColors.primaryLight,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${(progress * 100).round()}% used',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'By Category'),
            FinanceCard(
              child: budgets.isEmpty
                  ? const EmptyState(
                      title: 'No budget created',
                      message:
                          'Create category budgets to monitor your monthly limits.',
                      icon: Icons.account_balance_wallet_outlined,
                    )
                  : Column(
                      children: [
                        for (final budget in budgets)
                          BudgetProgressTile(budget: budget),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
