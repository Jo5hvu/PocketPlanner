import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/profile/providers/profile_settings_provider.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.savingsRate,
    required this.balanceHistory,
  });
  final double balance;
  final double income;
  final double expenses;
  final int savingsRate;
  final List<double> balanceHistory;
}

final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final totals = ref.watch(transactionTotalsProvider);
  final transactions = ref.watch(transactionsProvider);
  final openingBalance = ref.watch(profileSettingsProvider).openingBalance;
  final ordered = [...transactions]..sort((a, b) => a.date.compareTo(b.date));
  var runningBalance = openingBalance;
  final history = <double>[openingBalance];
  for (final transaction in ordered.where(
    (item) => item.kind != TransactionKind.transfer,
  )) {
    runningBalance += transaction.amount;
    history.add(runningBalance);
  }
  final savingsRate = totals.income == 0
      ? 0
      : (((totals.income - totals.expenses) / totals.income) * 100)
            .clamp(0, 100)
            .round();
  return DashboardSummary(
    balance:
        openingBalance +
        transactions
            .where((item) => item.kind != TransactionKind.transfer)
            .fold<double>(0, (sum, item) => sum + item.amount),
    income: totals.income,
    expenses: totals.expenses,
    savingsRate: savingsRate,
    balanceHistory: history.length > 8
        ? history.sublist(history.length - 8)
        : history,
  );
});

class SpendingCategory {
  const SpendingCategory(this.name, this.percentage, this.amount);
  final String name;
  final int percentage;
  final double amount;
}

final spendingProvider = Provider<List<SpendingCategory>>((ref) {
  final now = DateTime.now();
  final transactions = ref
      .watch(transactionsProvider)
      .where(
        (item) =>
            item.amount < 0 &&
            item.kind != TransactionKind.transfer &&
            item.date.year == now.year &&
            item.date.month == now.month,
      );
  double amountFor(SpendingGroup group) => transactions
      .where((item) => _effectiveGroup(item) == group)
      .fold<double>(0, (sum, item) => sum + item.amount.abs());
  final amounts = SpendingGroup.values.map(amountFor).toList();
  final total = amounts.fold<double>(0, (sum, amount) => sum + amount);
  int percentage(double amount) =>
      total == 0 ? 0 : ((amount / total) * 100).round();
  return [
    SpendingCategory('Needs', percentage(amounts[0]), amounts[0]),
    SpendingCategory('Wants', percentage(amounts[1]), amounts[1]),
    SpendingCategory('Savings', percentage(amounts[2]), amounts[2]),
    SpendingCategory('Investments', percentage(amounts[3]), amounts[3]),
  ];
});

SpendingGroup _effectiveGroup(TransactionItem item) {
  if (item.spendingGroup != null) return item.spendingGroup!;
  if (item.kind == TransactionKind.investment) return SpendingGroup.investments;
  return SpendingGroup.needs;
}
