import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/goals/providers/goals_provider.dart';
import 'package:pocket_planner/features/goals/widgets/goal_progress_card.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final saved = goals.fold<double>(0, (sum, goal) => sum + goal.current);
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Financial Goals',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total saved toward goals',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatRinggit(saved),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _GoalMetric(
                          value: '${goals.length}',
                          label: 'Active goals',
                        ),
                      ),
                      const Expanded(
                        child: _GoalMetric(value: '0', label: 'Completed'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Your Goals', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            if (goals.isEmpty)
              const FinanceCard(
                child: EmptyState(
                  title: 'No financial goals',
                  message: 'Create your first goal to start tracking savings.',
                  icon: Icons.flag_outlined,
                ),
              )
            else
              for (final goal in goals)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: FinanceCard(child: GoalProgressCard(goal: goal)),
                ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a new goal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalMetric extends StatelessWidget {
  const _GoalMetric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ],
  );
}
