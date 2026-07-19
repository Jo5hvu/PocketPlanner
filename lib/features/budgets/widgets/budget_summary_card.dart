import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';

class BudgetSummaryCard extends StatelessWidget {
  const BudgetSummaryCard({required this.budgets, required this.onTap, super.key});

  final List<BudgetCategory> budgets;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final allocatedSen = budgets.fold<int>(0, (sum, item) => sum + item.budgetSen);
    final spentSen = budgets.fold<int>(0, (sum, item) => sum + item.spentSen);
    final progress = allocatedSen == 0 ? 0.0 : (spentSen / allocatedSen).clamp(0, 1).toDouble();
    final over = spentSen > allocatedSen && allocatedSen > 0;
    final scheme = Theme.of(context).colorScheme;

    return FinanceCard(
      onTap: onTap,
      child: budgets.isEmpty
          ? Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(child: Text('No budget set for this month. Tap to create one.')),
                const Icon(Icons.chevron_right_rounded),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${formatRinggit(spentSen / 100)} spent',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      'of ${formatRinggit(allocatedSen / 100)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  color: over ? scheme.error : scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  over
                      ? '${formatRinggit((spentSen - allocatedSen) / 100)} over budget'
                      : '${formatRinggit((allocatedSen - spentSen) / 100)} remaining',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: over ? scheme.error : null,
                  ),
                ),
              ],
            ),
    );
  }
}
