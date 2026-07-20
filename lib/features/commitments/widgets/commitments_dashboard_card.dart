import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/core/widgets/finance_card.dart';

class CommitmentsDashboardCard extends StatelessWidget {
  const CommitmentsDashboardCard({
    required this.summary,
    required this.onTap,
    super.key,
  });

  final AsyncValue<({int count, int totalSen, int paidCount, int paidSen})>
  summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FinanceCard(
    onTap: onTap,
    child: summary.when(
      loading: () => const SizedBox(
        height: 60,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => const ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.error_outline_rounded, color: AppColors.expense),
        title: Text('Could not load commitments'),
        subtitle: Text('Tap to open and try again.'),
      ),
      data: (value) => Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primaryLight,
            foregroundColor: AppColors.primaryDark,
            child: Icon(Icons.event_repeat_rounded),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.count == 0
                      ? 'No active commitments'
                      : '${value.count} active commitment${value.count == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  formatRinggit(value.totalSen / 100),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('${value.paidCount} of ${value.count} paid this month'),
                const SizedBox(height: AppSpacing.xs),
                LinearProgressIndicator(
                  value: value.count == 0 ? 0 : value.paidCount / value.count,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(99),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
