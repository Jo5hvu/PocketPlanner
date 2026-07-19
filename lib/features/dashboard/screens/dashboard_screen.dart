import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/section_header.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/dashboard/providers/dashboard_provider.dart';
import 'package:pocket_planner/features/dashboard/widgets/balance_card.dart';
import 'package:pocket_planner/features/dashboard/widgets/spending_donut_chart.dart';
import 'package:pocket_planner/features/commitments/providers/commitments_provider.dart';
import 'package:pocket_planner/features/commitments/widgets/commitments_dashboard_card.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/budgets/widgets/budget_summary_card.dart';
import 'package:pocket_planner/features/goals/providers/goals_provider.dart';
import 'package:pocket_planner/features/goals/widgets/goal_progress_card.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:pocket_planner/features/transactions/widgets/transaction_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final spending = ref.watch(spendingProvider);
    final goals = ref.watch(goalsProvider);
    final transactions = ref.watch(transactionsProvider);
    final commitments = ref.watch(commitmentsSummaryProvider);
    final budgets = ref.watch(budgetsProvider);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                110,
              ),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good morning,',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Welcome 👋',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => context.push('/notifications'),
                        icon: const Badge(
                          smallSize: 7,
                          child: Icon(Icons.notifications_none_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  BalanceCard(summary: summary),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Monthly Budget',
                    actionLabel: 'View All',
                    onAction: () => context.push('/budgets'),
                  ),
                  BudgetSummaryCard(
                    budgets: budgets,
                    onTap: () => context.push('/budgets'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Monthly Commitments',
                    actionLabel: 'View All',
                    onAction: () => context.push('/commitments'),
                  ),
                  CommitmentsDashboardCard(
                    summary: commitments,
                    onTap: () => context.push('/commitments'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Spending Overview',
                    actionLabel: 'This Month',
                    onAction: () {},
                  ),
                  FinanceCard(child: SpendingDonutChart(categories: spending)),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Goals Progress',
                    actionLabel: 'View All',
                    onAction: () => context.go('/goals'),
                  ),
                  FinanceCard(
                    child: goals.isEmpty
                        ? const EmptyState(
                            title: 'No goals yet',
                            message: 'Create a goal to track progress here.',
                            icon: Icons.track_changes_outlined,
                          )
                        : Column(
                            children: [
                              for (final goal in goals)
                                GoalProgressCard(goal: goal, compact: true),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Recent Transactions',
                    actionLabel: 'View All',
                    onAction: () => context.go('/transactions'),
                  ),
                  FinanceCard(
                    child: transactions.isEmpty
                        ? const EmptyState(
                            title: 'No transactions yet',
                            message:
                                'Use the Add button to record your first transaction.',
                            icon: Icons.receipt_long_outlined,
                          )
                        : Column(
                            children: [
                              for (final transaction in transactions.take(4))
                                TransactionTile(transaction: transaction),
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
