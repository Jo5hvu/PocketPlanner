import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/config/app_environment.dart';
import 'package:pocket_planner/features/budgets/providers/budgets_provider.dart';
import 'package:pocket_planner/features/home_widget/models/monthly_budget_widget_data.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final monthlyBudgetWidgetDataProvider = Provider<MonthlyBudgetWidgetData>((
  ref,
) {
  final now = DateTime.now();
  final allocations = ref
      .watch(budgetAllocationsProvider)
      .where(
        (item) => item.month.year == now.year && item.month.month == now.month,
      );
  final transactions = ref
      .watch(transactionsProvider)
      .where(
        (item) =>
            item.date.year == now.year &&
            item.date.month == now.month &&
            item.amountSen < 0 &&
            item.kind != TransactionKind.transfer,
      );

  return MonthlyBudgetWidgetCalculator.build(
    monthlyBudgetSen: allocations.fold(0, (sum, item) => sum + item.amountSen),
    monthlySpentSen: transactions.fold(
      0,
      (sum, item) => sum + item.amountSen.abs(),
    ),
    isAuthenticated:
        !AppEnvironment.hasSupabaseConfig ||
        Supabase.instance.client.auth.currentUser != null,
    now: now,
  );
});
