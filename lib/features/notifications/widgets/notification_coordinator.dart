import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';
import 'package:pocket_planner/features/commitments/providers/commitments_provider.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';
import 'package:pocket_planner/features/goals/providers/goals_provider.dart';
import 'package:pocket_planner/features/goals/models/financial_goal.dart';
import 'package:pocket_planner/features/notifications/data/notification_service.dart';
import 'package:pocket_planner/features/notifications/models/notification_preferences.dart';
import 'package:pocket_planner/features/notifications/providers/notification_preferences_provider.dart';

class NotificationCoordinator extends ConsumerStatefulWidget {
  const NotificationCoordinator({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<NotificationCoordinator> createState() =>
      _NotificationCoordinatorState();
}

class _NotificationCoordinatorState
    extends ConsumerState<NotificationCoordinator> {
  String? _lastSignature;
  bool _syncing = false;

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(notificationPreferencesProvider);
    final commitments =
        ref.watch(commitmentsProvider).value ?? const <MonthlyCommitment>[];
    final goals = ref.watch(goalsProvider);
    final now = DateTime.now();
    final budgets = ref
        .watch(budgetsProvider)
        .where(
          (budget) =>
              budget.allocation.month.year == now.year &&
              budget.allocation.month.month == now.month,
        )
        .toList();
    final signature = [
      preferences.enabled,
      preferences.budgetAlerts,
      preferences.commitmentReminders,
      preferences.goalUpdates,
      for (final item in commitments)
        '${item.id}:${item.dueDay}:${item.isActive}',
      for (final goal in goals)
        '${goal.id}:${goal.currentSen}:${goal.targetSen}:${goal.targetDate}',
      for (final budget in budgets)
        '${budget.allocation.id}:${budget.spentSen}:${budget.budgetSen}',
    ].join('|');
    if (_lastSignature != signature && !_syncing) {
      _lastSignature = signature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sync(preferences, commitments, goals, budgets);
      });
    }
    return widget.child;
  }

  Future<void> _sync(
    NotificationPreferences preferences,
    List<MonthlyCommitment> commitments,
    List<FinancialGoal> goals,
    List<BudgetCategory> budgets,
  ) async {
    if (_syncing) return;
    _syncing = true;
    final service = NotificationService.instance;
    try {
      if (!preferences.enabled) {
        await service.cancelAll();
        return;
      }
      if (preferences.commitmentReminders) {
        await service.syncCommitments(commitments);
      } else {
        await service.cancelCommitmentReminders();
      }
      if (preferences.goalUpdates) {
        await service.syncGoals(goals);
        await _notifyGoalMilestones(goals);
      } else {
        await service.cancelGoalReminders();
      }
      if (preferences.budgetAlerts) await _notifyBudgetThresholds(budgets);
    } on Object {
      // Scheduling failures must never interrupt financial data entry.
    } finally {
      _syncing = false;
    }
  }

  Future<void> _notifyBudgetThresholds(List<BudgetCategory> budgets) async {
    final storage = ref.read(sharedPreferencesProvider);
    for (final budget in budgets) {
      if (budget.budgetSen <= 0) continue;
      final percent = (budget.spentSen * 100 / budget.budgetSen).floor();
      final threshold = percent > 100
          ? 101
          : percent >= 100
          ? 100
          : percent >= 80
          ? 80
          : 0;
      if (threshold == 0) continue;
      final key = 'notified_budget_${budget.allocation.id}_$threshold';
      if (storage.getBool(key) == true) continue;
      await NotificationService.instance.show(
        id: stableNotificationId(key),
        title: threshold == 101
            ? '${budget.name} budget exceeded'
            : threshold == 100
            ? '${budget.name} budget fully used'
            : '${budget.name} budget at $percent%',
        body: threshold == 101
            ? "Spending is now above this month's allocation."
            : 'Review your spending and remaining monthly budget.',
        payload: 'budget:${budget.allocation.id}',
      );
      for (final reached in const [80, 100, 101]) {
        if (reached <= threshold) {
          await storage.setBool(
            'notified_budget_${budget.allocation.id}_$reached',
            true,
          );
        }
      }
    }
  }

  Future<void> _notifyGoalMilestones(List<FinancialGoal> goals) async {
    final storage = ref.read(sharedPreferencesProvider);
    for (final goal in goals) {
      final percent = (goal.progress * 100).floor();
      final milestone = percent >= 100
          ? 100
          : percent >= 75
          ? 75
          : percent >= 50
          ? 50
          : percent >= 25
          ? 25
          : 0;
      if (milestone == 0) continue;
      final key = 'notified_goal_${goal.id}_$milestone';
      if (storage.getBool(key) == true) continue;
      await NotificationService.instance.show(
        id: stableNotificationId(key),
        title: milestone == 100
            ? '${goal.name} completed!'
            : '${goal.name} reached $milestone%',
        body: milestone == 100
            ? 'Congratulations - you reached your financial target.'
            : 'Keep going. Your goal is making steady progress.',
        payload: 'goal:${goal.id}',
      );
      for (final reached in const [25, 50, 75, 100]) {
        if (reached <= milestone) {
          await storage.setBool('notified_goal_${goal.id}_$reached', true);
        }
      }
    }
  }
}
