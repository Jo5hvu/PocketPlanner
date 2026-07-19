import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/dashboard/providers/dashboard_provider.dart';

class SpendingDonutChart extends StatelessWidget {
  const SpendingDonutChart({required this.categories, super.key});
  final List<SpendingCategory> categories;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final total = categories.fold<double>(
        0,
        (sum, item) => sum + item.amount,
      );
      if (total == 0) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(
            children: [
              Icon(
                Icons.donut_large_outlined,
                size: 44,
                color: AppColors.muted,
              ),
              SizedBox(height: AppSpacing.sm),
              Text('Add an expense or commitment to see your breakdown.'),
            ],
          ),
        );
      }
      final compact = constraints.maxWidth < 350;
      final chart = SizedBox(
        width: 150,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PieChart(
              PieChartData(
                centerSpaceRadius: 43,
                sectionsSpace: 2,
                startDegreeOffset: -90,
                sections: [
                  for (var index = 0; index < categories.length; index++)
                    PieChartSectionData(
                      value: categories[index].percentage.toDouble(),
                      color: categories[index].color,
                      radius: 26,
                      showTitle: false,
                    ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatCompactRinggit(total),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Spending + commitments',
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(fontSize: 9),
                ),
              ],
            ),
          ],
        ),
      );
      final legend = Column(
        children: [
          for (var index = 0; index < categories.length; index++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: categories[index].color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                categories[index].name,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                            Text(
                              '${categories[index].percentage}%',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                        Text(
                          formatRinggit(categories[index].amount),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
      return compact
          ? Column(children: [chart, legend])
          : Row(
              children: [
                chart,
                const SizedBox(width: AppSpacing.md),
                Expanded(child: legend),
              ],
            );
    },
  );
}
