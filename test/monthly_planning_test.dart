import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';
import 'package:pocket_planner/features/commitments/providers/commitments_provider.dart';
import 'package:pocket_planner/features/monthly_plan/models/monthly_money_plan.dart';
import 'package:pocket_planner/features/monthly_plan/providers/monthly_plan_provider.dart';
import 'package:pocket_planner/features/monthly_plan/providers/money_sync_provider.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('monthly income is safely allocated in sen', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final plan = MonthlyMoneyPlan(
      month: DateTime.now(),
      salarySen: 500000,
      sideIncomeSen: 50000,
      allowancesSen: 10000,
      accountAllocationsSen: const {'cimb': 200000, 'asb': 150000},
    );
    await container.read(moneySyncProvider).savePlanAndBalances(plan);
    expect(container.read(currentMonthlyPlanProvider).totalIncomeSen, 560000);
    expect(container.read(currentMonthlyPlanProvider).unallocatedSen, 210000);
    expect(
      container
          .read(accountsProvider)
          .firstWhere((account) => account.id == 'cimb')
          .balanceSen,
      200000,
    );
  });

  test(
    'editing an account synchronizes its current monthly allocation',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      final cimb = container
          .read(accountsProvider)
          .firstWhere((account) => account.id == 'cimb')
          .copyWith(balanceSen: 88000);
      await container.read(accountsProvider.notifier).update(cimb);
      await container.read(moneySyncProvider).syncAccountToCurrentPlan(cimb);
      expect(
        container
            .read(currentMonthlyPlanProvider)
            .accountAllocationsSen['cimb'],
        88000,
      );
    },
  );

  test(
    'commitment checklist completion is stored for the current month',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);
      await container.read(commitmentsProvider.future);
      await container
          .read(commitmentsProvider.notifier)
          .add(
            name: 'Internet',
            amountSen: 12900,
            dueDay: 10,
            category: CommitmentCategory.utilities,
          );
      final item = container.read(commitmentsProvider).requireValue.single;
      await container
          .read(commitmentsProvider.notifier)
          .togglePaid(item, DateTime.now());
      expect(
        container
            .read(commitmentsProvider)
            .requireValue
            .single
            .isPaidFor(DateTime.now()),
        isTrue,
      );
      expect(
        container.read(commitmentsSummaryProvider).requireValue.paidCount,
        1,
      );
    },
  );

  test('detailed budget envelope stores its account and tabung', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    await container
        .read(budgetAllocationsProvider.notifier)
        .saveAllocation(
          name: 'Vehicle Maintenance',
          group: SpendingGroup.savings,
          month: DateTime.now(),
          amountSen: 25000,
          accountId: 'maybank',
          savingsPocket: 'Car Tabung',
        );
    final envelope = container.read(budgetsProvider).single;
    expect(envelope.name, 'Vehicle Maintenance');
    expect(envelope.allocation.accountId, 'maybank');
    expect(envelope.allocation.savingsPocket, 'Car Tabung');
  });
}
