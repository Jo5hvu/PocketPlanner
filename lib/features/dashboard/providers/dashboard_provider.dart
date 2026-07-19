import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:pocket_planner/features/categories/models/financial_category.dart';
import 'package:pocket_planner/features/categories/providers/categories_provider.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';
import 'package:pocket_planner/features/commitments/providers/commitments_provider.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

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
  final ordered = [...transactions]..sort((a, b) => a.date.compareTo(b.date));
  var runningBalanceSen = 0;
  final history = <double>[0];
  for (final transaction in ordered.where(
    (item) => item.kind != TransactionKind.transfer,
  )) {
    runningBalanceSen += transaction.amountSen;
    history.add(runningBalanceSen / 100);
  }
  final savingsRate = totals.income == 0
      ? 0
      : (((totals.income - totals.expenses) / totals.income) * 100)
            .clamp(0, 100)
            .round();
  return DashboardSummary(
    balance:
        transactions
            .where((item) => item.kind != TransactionKind.transfer)
            .fold<int>(0, (sum, item) => sum + item.amountSen) /
        100,
    income: totals.income,
    expenses: totals.expenses,
    savingsRate: savingsRate,
    balanceHistory: history.length > 8
        ? history.sublist(history.length - 8)
        : history,
  );
});

class SpendingCategory {
  const SpendingCategory({
    required this.name,
    required this.percentage,
    required this.amountSen,
    required this.color,
  });
  final String name;
  final int percentage;
  final int amountSen;
  final Color color;
  double get amount => amountSen / 100;
}

final spendingProvider = Provider<List<SpendingCategory>>((ref) {
  final now = DateTime.now();
  final categories =
      ref.watch(categoriesProvider).value ?? const <FinancialCategory>[];
  final categoryById = {
    for (final category in categories) category.id: category,
  };
  final transactions = ref
      .watch(transactionsProvider)
      .where(
        (item) =>
            item.amountSen < 0 &&
            item.kind != TransactionKind.transfer &&
            item.date.year == now.year &&
            item.date.month == now.month,
      );
  final amounts = <String, int>{};
  final labels = <String, String>{};
  final colors = <String, Color>{};

  void add(String key, String label, int amountSen, Color color) {
    amounts.update(
      key,
      (value) => value + amountSen,
      ifAbsent: () => amountSen,
    );
    labels[key] = label;
    colors[key] = color;
  }

  for (final transaction in transactions) {
    final category = categoryById[transaction.categoryId];
    if (category != null) {
      add(
        category.id,
        category.name,
        transaction.amountSen.abs(),
        category.color,
      );
    } else {
      final legacy = transaction.spendingGroup;
      add(
        'legacy-${legacy?.name ?? 'uncategorised'}',
        legacy == null ? 'Uncategorised' : _legacyGroupLabel(legacy),
        transaction.amountSen.abs(),
        _legacyGroupColor(legacy),
      );
    }
  }

  final commitments =
      ref.watch(commitmentsProvider).value ?? const <MonthlyCommitment>[];
  for (final commitment in commitments.where((item) => item.isActive)) {
    final matchingCategory = _categoryForCommitment(commitment, categories);
    if (matchingCategory != null) {
      add(
        matchingCategory.id,
        matchingCategory.name,
        commitment.amountSen,
        matchingCategory.color,
      );
    } else {
      final label = commitment.category.label;
      add(
        'commitment-${commitment.category.name}',
        label,
        commitment.amountSen,
        _commitmentColor(commitment.category),
      );
    }
  }

  final total = amounts.values.fold<int>(0, (sum, amount) => sum + amount);
  final result =
      amounts.entries
          .map(
            (entry) => SpendingCategory(
              name: labels[entry.key]!,
              percentage: total == 0
                  ? 0
                  : ((entry.value * 100) / total).round(),
              amountSen: entry.value,
              color: colors[entry.key]!,
            ),
          )
          .toList()
        ..sort((a, b) => b.amountSen.compareTo(a.amountSen));
  return result;
});

FinancialCategory? _categoryForCommitment(
  MonthlyCommitment commitment,
  List<FinancialCategory> categories,
) {
  final expected = commitment.category.label.toLowerCase();
  for (final category in categories) {
    if (category.type != CategoryType.income &&
        category.name.trim().toLowerCase() == expected) {
      return category;
    }
  }
  return null;
}

String _legacyGroupLabel(SpendingGroup group) => switch (group) {
  SpendingGroup.needs => 'Needs',
  SpendingGroup.wants => 'Wants',
  SpendingGroup.savings => 'Savings',
  SpendingGroup.investments => 'Investments',
};

Color _legacyGroupColor(SpendingGroup? group) => switch (group) {
  SpendingGroup.needs => const Color(0xFF3B6FD8),
  SpendingGroup.wants => const Color(0xFFE07A3F),
  SpendingGroup.savings => const Color(0xFF247B73),
  SpendingGroup.investments => const Color(0xFF8B5BB7),
  null => const Color(0xFF607D8B),
};

Color _commitmentColor(CommitmentCategory category) => switch (category) {
  CommitmentCategory.housing => const Color(0xFF3B6FD8),
  CommitmentCategory.utilities => const Color(0xFFE07A3F),
  CommitmentCategory.transport => const Color(0xFF247B73),
  CommitmentCategory.insurance => const Color(0xFF8B5BB7),
  CommitmentCategory.subscription => const Color(0xFFC94C4C),
  CommitmentCategory.loan => const Color(0xFF795548),
  CommitmentCategory.other => const Color(0xFF607D8B),
};
