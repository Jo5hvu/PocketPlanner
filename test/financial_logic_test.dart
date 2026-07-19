import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';
import 'package:pocket_planner/features/dashboard/providers/dashboard_provider.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'dashboard starts empty and recalculates from persisted transactions',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      var container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(() => container.dispose());

      expect(container.read(transactionsProvider), isEmpty);
      expect(container.read(dashboardSummaryProvider).balance, 0);

      await container
          .read(transactionsProvider.notifier)
          .add(
            title: 'Client payment',
            account: 'Bank account',
            amount: 500,
            kind: TransactionKind.income,
            date: DateTime.now(),
          );
      await container
          .read(transactionsProvider.notifier)
          .add(
            title: 'Meal',
            account: 'Cash',
            amount: 200,
            kind: TransactionKind.expense,
            spendingGroup: SpendingGroup.wants,
            date: DateTime.now(),
          );

      final summary = container.read(dashboardSummaryProvider);
      expect(summary.balance, 300);
      expect(summary.income, 500);
      expect(summary.expenses, 200);
      expect(summary.savingsRate, 60);

      final spending = container.read(spendingProvider);
      expect(spending.firstWhere((item) => item.name == 'Wants').amount, 200);
      expect(
        spending.firstWhere((item) => item.name == 'Wants').percentage,
        100,
      );

      container.dispose();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      expect(container.read(transactionsProvider), hasLength(2));
    },
  );

  test('money is rounded to sen before it reaches dashboard totals', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    await container
        .read(transactionsProvider.notifier)
        .add(
          title: 'Rounded',
          account: 'Cash',
          amount: 10.999,
          kind: TransactionKind.income,
          date: DateTime.now(),
        );
    expect(container.read(dashboardSummaryProvider).income, 11);
    expect(container.read(transactionsProvider).single.amountSen, 1100);
  });

  test('invalid amounts are rejected before corrupting totals', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    for (final amount in <double>[double.nan, double.infinity, 0.001, -1]) {
      expect(
        () => container
            .read(transactionsProvider.notifier)
            .add(
              title: 'Invalid',
              account: 'Cash',
              amount: amount,
              kind: TransactionKind.expense,
              date: DateTime.now(),
            ),
        throwsArgumentError,
      );
    }
    expect(container.read(transactionsProvider), isEmpty);
  });

  test('zero budget has safe progress', () {
    final budget = BudgetCategory(
      allocation: BudgetAllocation(
        id: 'test-budget',
        group: SpendingGroup.needs,
        month: DateTime(2026, 7),
        amountSen: 0,
      ),
      spentSen: 0,
    );
    expect(budget.progress, 0);
  });
}
