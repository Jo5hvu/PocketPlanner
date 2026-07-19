import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/features/home_widget/models/monthly_budget_widget_data.dart';

void main() {
  final month = DateTime(2026, 7, 19, 12);

  MonthlyBudgetWidgetData calculate(int budget, int spent) =>
      MonthlyBudgetWidgetCalculator.build(
        monthlyBudgetSen: budget,
        monthlySpentSen: spent,
        isAuthenticated: true,
        now: month,
      );

  test('zero budget safely reports no usage', () {
    final result = calculate(0, 5000);
    expect(result.hasBudget, isFalse);
    expect(result.percentageUsed, 0);
    expect(result.isOverBudget, isFalse);
  });

  test('zero spending leaves the complete budget remaining', () {
    final result = calculate(100000, 0);
    expect(result.remainingBudgetSen, 100000);
    expect(result.percentageUsed, 0);
  });

  test('partial usage is calculated in integer sen', () {
    final result = calculate(100000, 37500);
    expect(result.remainingBudgetSen, 62500);
    expect(result.percentageUsed, 38);
    expect(result.monthLabel, 'July 2026');
  });

  test('exact usage reports 100 percent', () {
    final result = calculate(100000, 100000);
    expect(result.percentageUsed, 100);
    expect(result.isOverBudget, isFalse);
    expect(result.remainingBudgetSen, 0);
  });

  test('over-budget usage can exceed 100 percent', () {
    final result = calculate(100000, 125000);
    expect(result.percentageUsed, 125);
    expect(result.isOverBudget, isTrue);
    expect(result.overspentAmountSen, 25000);
  });

  test('negative inputs are clamped to zero', () {
    final result = calculate(-100, -200);
    expect(result.monthlyBudgetSen, 0);
    expect(result.monthlySpentSen, 0);
    expect(result.remainingBudgetSen, 0);
  });
}
