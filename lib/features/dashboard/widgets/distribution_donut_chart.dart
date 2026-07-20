import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';

class DistributionItem {
  const DistributionItem({
    required this.label,
    required this.valueSen,
    required this.color,
  });
  final String label;
  final int valueSen;
  final Color color;
}

class DistributionDonutChart extends StatelessWidget {
  const DistributionDonutChart({
    required this.items,
    required this.centerLabel,
    super.key,
  });
  final List<DistributionItem> items;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    final visible = items.where((item) => item.valueSen > 0).toList();
    final total = visible.fold<int>(0, (sum, item) => sum + item.valueSen);
    if (total == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(child: Text('Add values to see the distribution.')),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: 58,
                  sectionsSpace: 3,
                  startDegreeOffset: -90,
                  sections: [
                    for (final item in visible)
                      PieChartSectionData(
                        value: item.valueSen.toDouble(),
                        color: item.color,
                        radius: 34,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    formatRinggit(total / 100),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            for (final item in visible)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: item.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text('${item.label}  ${formatRinggit(item.valueSen / 100)}'),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
