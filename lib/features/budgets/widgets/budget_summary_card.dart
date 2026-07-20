import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';

class BudgetSummaryCard extends StatelessWidget {
  const BudgetSummaryCard({
    required this.budgets,
    required this.onTap,
    super.key,
  });

  final List<BudgetCategory> budgets;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final allocatedSen = budgets.fold<int>(
      0,
      (sum, item) => sum + item.budgetSen,
    );
    final scheme = Theme.of(context).colorScheme;

    return FinanceCard(
      onTap: onTap,
      child: budgets.isEmpty
          ? Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: Text(
                    'No budget set for this month. Tap to create one.',
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            )
          : Row(
              children: [
                SizedBox.square(
                  dimension: 132,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          centerSpaceRadius: 39,
                          sectionsSpace: 2,
                          startDegreeOffset: -90,
                          sections: [
                            for (final budget in budgets)
                              PieChartSectionData(
                                value: budget.budgetSen.toDouble(),
                                color: budget.color,
                                radius: 20,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Planned',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            formatCompactRinggit(allocatedSen / 100),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${budgets.length} money envelopes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      for (final budget in budgets.take(4))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: budget.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  budget.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                formatCompactRinggit(budget.budget),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      if (budgets.length > 4)
                        Text(
                          '+${budgets.length - 4} more',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
    );
  }
}
