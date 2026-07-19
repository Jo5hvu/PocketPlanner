import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/goals/models/financial_goal.dart';

class GoalProgressCard extends StatelessWidget {
  const GoalProgressCard({required this.goal, this.compact = false, super.key});
  final FinancialGoal goal;
  final bool compact;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: compact ? AppSpacing.xs : AppSpacing.sm,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: compact ? 22 : 26,
          backgroundColor: goal.color.withValues(alpha: .12),
          foregroundColor: goal.color,
          child: Icon(goal.icon),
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
                      goal.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${(goal.progress * 100).round()}%',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${formatCompactRinggit(goal.current)} / ${formatCompactRinggit(goal.target)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(
                value: goal.progress,
                minHeight: 7,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                color: goal.color,
                backgroundColor: goal.color.withValues(alpha: .12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
