import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/accounts/models/financial_account.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/monthly_plan/models/monthly_money_plan.dart';
import 'package:pocket_planner/features/monthly_plan/providers/monthly_plan_provider.dart';

final moneySyncProvider = Provider(MoneySyncController.new);

class MoneySyncController {
  MoneySyncController(this._ref);
  final Ref _ref;

  Future<void> savePlanAndBalances(MonthlyMoneyPlan plan) async {
    await _ref.read(monthlyPlansProvider.notifier).savePlan(plan);
    await _ref
        .read(accountsProvider.notifier)
        .updateBalances(plan.accountAllocationsSen);
  }

  Future<void> syncAccountToCurrentPlan(FinancialAccount account) async {
    final plan = _ref.read(currentMonthlyPlanProvider);
    await _ref
        .read(monthlyPlansProvider.notifier)
        .savePlan(
          MonthlyMoneyPlan(
            month: plan.month,
            salarySen: plan.salarySen,
            sideIncomeSen: plan.sideIncomeSen,
            allowancesSen: plan.allowancesSen,
            accountAllocationsSen: {
              ...plan.accountAllocationsSen,
              account.id: account.balanceSen,
            },
          ),
        );
  }
}
