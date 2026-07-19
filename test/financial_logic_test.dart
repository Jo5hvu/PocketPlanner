import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/dashboard/providers/dashboard_provider.dart';
import 'package:pocket_planner/features/profile/providers/profile_settings_provider.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'dashboard starts empty and recalculates from persisted user inputs',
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
          .read(profileSettingsProvider.notifier)
          .setOpeningBalance(1000);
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
      expect(summary.balance, 1300);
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
      expect(container.read(profileSettingsProvider).openingBalance, 1000);
    },
  );
}
