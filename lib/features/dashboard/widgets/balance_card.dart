import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/dashboard/providers/dashboard_provider.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({required this.summary, super.key});
  final DashboardSummary summary;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.primaryDark, Color(0xFF16D18B)],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ),
      borderRadius: BorderRadius.circular(AppRadii.lg),
      boxShadow: AppShadows.card,
    ),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Current Balance',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.visibility_outlined,
                          color: Colors.white70,
                          size: 17,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      formatRinggit(summary.balance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    const Text(
                      'Net recorded transactions',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (summary.balanceHistory.length > 1)
                SizedBox(
                  width: 105,
                  height: 65,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineTouchData: const LineTouchData(enabled: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: Colors.white,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: false),
                          spots: [
                            for (
                              var index = 0;
                              index < summary.balanceHistory.length;
                              index++
                            )
                              FlSpot(
                                index.toDouble(),
                                summary.balanceHistory[index],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(AppRadii.lg),
            ),
          ),
          child: Row(
            children: [
              FinanceMetric(
                label: 'Monthly Income',
                value: formatCompactRinggit(summary.income),
                color: AppColors.income,
              ),
              FinanceMetric(
                label: 'Monthly Expenses',
                value: formatCompactRinggit(summary.expenses),
                color: AppColors.expense,
              ),
              FinanceMetric(
                label: 'Savings Rate',
                value: '${summary.savingsRate}%',
                color: AppColors.income,
                showDivider: false,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class FinanceMetric extends StatelessWidget {
  const FinanceMetric({
    required this.label,
    required this.value,
    required this.color,
    this.showDivider = true,
    super.key,
  });
  final String label;
  final String value;
  final Color color;
  final bool showDivider;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                right: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontSize: 10),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}
