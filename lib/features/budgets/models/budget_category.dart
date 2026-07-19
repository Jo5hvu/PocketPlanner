import 'package:flutter/material.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

extension SpendingGroupPresentation on SpendingGroup {
  String get label => switch (this) {
    SpendingGroup.needs => 'Needs',
    SpendingGroup.wants => 'Wants',
    SpendingGroup.savings => 'Savings',
    SpendingGroup.investments => 'Investments',
  };

  IconData get icon => switch (this) {
    SpendingGroup.needs => Icons.home_outlined,
    SpendingGroup.wants => Icons.shopping_bag_outlined,
    SpendingGroup.savings => Icons.savings_outlined,
    SpendingGroup.investments => Icons.trending_up_rounded,
  };

  Color get color => switch (this) {
    SpendingGroup.needs => const Color(0xFF247B73),
    SpendingGroup.wants => const Color(0xFFE07A3F),
    SpendingGroup.savings => const Color(0xFF3B6FD8),
    SpendingGroup.investments => const Color(0xFF8B5BB7),
  };
}

class BudgetAllocation {
  const BudgetAllocation({
    required this.id,
    required this.group,
    required this.month,
    required this.amountSen,
  });

  final String id;
  final SpendingGroup group;
  final DateTime month;
  final int amountSen;

  Map<String, Object> toJson() => {
    'id': id,
    'group': group.name,
    'month': month.toIso8601String(),
    'amountSen': amountSen,
  };

  factory BudgetAllocation.fromJson(Map<String, dynamic> json) =>
      BudgetAllocation(
        id: json['id'] as String,
        group: SpendingGroup.values.byName(json['group'] as String),
        month: DateTime.parse(json['month'] as String),
        amountSen: (json['amountSen'] as num).toInt(),
      );
}

class BudgetCategory {
  const BudgetCategory({
    required this.allocation,
    required this.spentSen,
  });

  final BudgetAllocation allocation;
  final int spentSen;
  String get name => allocation.group.label;
  SpendingGroup get group => allocation.group;
  int get budgetSen => allocation.amountSen;
  double get spent => spentSen / 100;
  double get budget => budgetSen / 100;
  IconData get icon => group.icon;
  Color get color => isOverBudget ? Colors.red.shade700 : group.color;
  bool get isOverBudget => spentSen > budgetSen;
  int get remainingSen => budgetSen - spentSen;
  double get progress => budgetSen <= 0
      ? 0
      : (spentSen / budgetSen).clamp(0, 1).toDouble();
}
