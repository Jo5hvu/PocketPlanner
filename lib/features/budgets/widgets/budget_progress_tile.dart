import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';

class BudgetProgressTile extends StatelessWidget {
  const BudgetProgressTile({required this.budget, super.key});
  final BudgetCategory budget;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: budget.color.withValues(alpha: .12),
          foregroundColor: budget.color,
          child: Icon(budget.icon, size: 20),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      budget.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${(budget.progress * 100).round()}%',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${formatCompactRinggit(budget.spent)} / ${formatCompactRinggit(budget.budget)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(
                value: budget.progress,
                minHeight: 7,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                color: budget.color,
                backgroundColor: budget.color.withValues(alpha: .12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
