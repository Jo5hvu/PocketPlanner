import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';
import 'package:pocket_planner/core/widgets/section_header.dart';
import 'package:pocket_planner/core/widgets/state_views.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/accounts/models/financial_account.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/budgets/widgets/budget_summary_card.dart';
import 'package:pocket_planner/features/commitments/providers/commitments_provider.dart';
import 'package:pocket_planner/features/dashboard/widgets/distribution_donut_chart.dart';
import 'package:pocket_planner/features/goals/providers/goals_provider.dart';
import 'package:pocket_planner/features/goals/widgets/goal_progress_card.dart';
import 'package:pocket_planner/features/monthly_plan/providers/monthly_plan_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final commitments = ref.watch(commitmentsProvider);
    final budgets = ref.watch(budgetsProvider);
    final accounts = ref.watch(accountsProvider);
    final netWorthSen = ref.watch(totalNetWorthSenProvider);
    final monthlyPlan = ref.watch(currentMonthlyPlanProvider);
    final investmentSen = accounts
        .where((account) => account.type == FinancialAccountType.investment)
        .fold<int>(0, (sum, account) => sum + account.balanceSen);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            110,
          ),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 21,
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.person_rounded, color: AppColors.navy),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pocket Planner',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Your monthly money overview',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => context.push('/notifications'),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                    Color(0xFF32C69F),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                boxShadow: AppShadows.card,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/accounts'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'MY WALLET',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: Colors.white70,
                                      letterSpacing: 1.2,
                                    ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          formatRinggit(netWorthSen / 100),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontSize: 34,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${formatRinggit(investmentSen / 100)} in savings & investments',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ),
                            Text(
                              '${accounts.length} accounts',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'My Accounts',
              actionLabel: 'Manage',
              onAction: () => context.push('/accounts'),
            ),
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: accounts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final account = accounts[index];
                  return SizedBox(
                    width: 150,
                    child: FinanceCard(
                      onTap: () => context.push('/accounts'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            formatRinggit(account.balanceSen / 100),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'This Month\'s Income Plan',
              actionLabel: 'Plan',
              onAction: () => context.push('/monthly-plan'),
            ),
            FinanceCard(
              onTap: () => context.push('/monthly-plan'),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(child: Icon(Icons.call_split_rounded)),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatRinggit(monthlyPlan.totalIncomeSen / 100),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${formatRinggit(monthlyPlan.totalAllocatedSen / 100)} divided into accounts',
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  DistributionDonutChart(
                    centerLabel: 'Allocated',
                    items: [
                      for (var index = 0; index < accounts.length; index++)
                        DistributionItem(
                          label: accounts[index].name,
                          valueSen:
                              monthlyPlan.accountAllocationsSen[accounts[index]
                                  .id] ??
                              0,
                          color: _chartColors[index % _chartColors.length],
                        ),
                    ],
                  ),
                ],
              ),
            ),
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
            FinanceCard(
              child: commitments.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => const EmptyState(
                  title: 'Could not load commitments',
                  message: 'Open commitments to try again.',
                  icon: Icons.error_outline,
                ),
                data: (items) {
                  final active = items.where((item) => item.isActive).toList();
                  return Column(
                    children: [
                      DistributionDonutChart(
                        centerLabel: 'Monthly total',
                        items: [
                          for (var index = 0; index < active.length; index++)
                            DistributionItem(
                              label: active[index].name,
                              valueSen: active[index].amountSen,
                              color: _chartColors[index % _chartColors.length],
                            ),
                        ],
                      ),
                      const Divider(height: AppSpacing.xl),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'This month\'s checklist',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (active.isEmpty)
                        const Text('No active monthly commitments yet.')
                      else
                        for (final item in active)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: item.isPaidFor(DateTime.now()),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(item.name),
                            subtitle: Text(formatRinggit(item.amountSen / 100)),
                            onChanged: (_) => ref
                                .read(commitmentsProvider.notifier)
                                .togglePaid(item, DateTime.now()),
                          ),
                    ],
                  );
                },
              ),
            ),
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
          ],
        ),
      ),
    );
  }
}

const _chartColors = <Color>[
  Color(0xFF247B73),
  Color(0xFF3B6FD8),
  Color(0xFF8B5BB7),
  Color(0xFFE07A3F),
  Color(0xFF2F9E44),
  Color(0xFFD9485F),
  Color(0xFF0B7285),
];
