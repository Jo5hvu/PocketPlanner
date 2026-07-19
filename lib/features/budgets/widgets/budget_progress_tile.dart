import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';

class BudgetProgressTile extends StatelessWidget {
  const BudgetProgressTile({
    required this.budget,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });
  final BudgetCategory budget;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.xs,
      AppSpacing.sm,
    ),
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
                    budget.isOverBudget
                        ? '${formatCompactRinggit(budget.remainingSen.abs() / 100)} over'
                        : '${(budget.progress * 100).round()}%',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: budget.isOverBudget ? Theme.of(context).colorScheme.error : null,
                    ),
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
        PopupMenuButton<String>(
          onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit budget')),
            PopupMenuItem(value: 'delete', child: Text('Delete budget')),
          ],
        ),
      ],
    ),
  );
}
