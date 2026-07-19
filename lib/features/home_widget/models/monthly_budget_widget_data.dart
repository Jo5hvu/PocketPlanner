import 'package:intl/intl.dart';

class MonthlyBudgetWidgetData {
  const MonthlyBudgetWidgetData({
    required this.monthLabel,
    this.currencyCode = 'MYR',
    required this.monthlyBudgetSen,
    required this.monthlySpentSen,
    required this.remainingBudgetSen,
    required this.overspentAmountSen,
    required this.percentageUsed,
    required this.isOverBudget,
    required this.hasBudget,
    required this.hideAmounts,
    required this.isAuthenticated,
    required this.isStale,
    required this.updatedAt,
  });

  final String monthLabel;
  final String currencyCode;
  final int monthlyBudgetSen;
  final int monthlySpentSen;
  final int remainingBudgetSen;
  final int overspentAmountSen;
  final int percentageUsed;
  final bool isOverBudget;
  final bool hasBudget;
  final bool hideAmounts;
  final bool isAuthenticated;
  final bool isStale;
  final DateTime updatedAt;
}

class MonthlyBudgetWidgetCalculator {
  const MonthlyBudgetWidgetCalculator._();

  static MonthlyBudgetWidgetData build({
    required int monthlyBudgetSen,
    required int monthlySpentSen,
    required bool isAuthenticated,
    bool hideAmounts = false,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final budget = monthlyBudgetSen < 0 ? 0 : monthlyBudgetSen;
    final spent = monthlySpentSen < 0 ? 0 : monthlySpentSen;
    final difference = budget - spent;

    return MonthlyBudgetWidgetData(
      monthLabel: DateFormat('MMMM yyyy').format(timestamp),
      monthlyBudgetSen: budget,
      monthlySpentSen: spent,
      remainingBudgetSen: difference > 0 ? difference : 0,
      overspentAmountSen: difference < 0 ? -difference : 0,
      percentageUsed: budget == 0 ? 0 : ((spent * 100) / budget).round(),
      isOverBudget: budget > 0 && spent > budget,
      hasBudget: budget > 0,
      hideAmounts: hideAmounts,
      isAuthenticated: isAuthenticated,
      isStale: false,
      updatedAt: timestamp,
    );
  }
}
