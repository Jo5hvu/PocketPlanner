import 'package:flutter/material.dart';

enum CommitmentCategory {
  housing,
  utilities,
  transport,
  insurance,
  subscription,
  loan,
  other,
}

class MonthlyCommitment {
  const MonthlyCommitment({
    required this.id,
    required this.name,
    required this.amountSen,
    required this.dueDay,
    required this.category,
    this.isActive = true,
    this.paidMonths = const {},
  });

  final String id;
  final String name;
  final int amountSen;
  final int dueDay;
  final CommitmentCategory category;
  final bool isActive;
  final Set<String> paidMonths;

  bool isPaidFor(DateTime month) => paidMonths.contains(monthKey(month));

  double get amount => amountSen / 100;

  MonthlyCommitment copyWith({
    String? name,
    int? amountSen,
    int? dueDay,
    CommitmentCategory? category,
    bool? isActive,
    Set<String>? paidMonths,
  }) => MonthlyCommitment(
    id: id,
    name: name ?? this.name,
    amountSen: amountSen ?? this.amountSen,
    dueDay: dueDay ?? this.dueDay,
    category: category ?? this.category,
    isActive: isActive ?? this.isActive,
    paidMonths: paidMonths ?? this.paidMonths,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amountSen': amountSen,
    'dueDay': dueDay,
    'category': category.name,
    'isActive': isActive,
    'paidMonths': paidMonths.toList(),
  };

  factory MonthlyCommitment.fromJson(Map<String, dynamic> json) {
    final amount = json['amountSen'];
    final day = json['dueDay'];
    return MonthlyCommitment(
      id: json['id'] as String,
      name: json['name'] as String,
      amountSen: (amount as num).toInt(),
      dueDay: (day as num).toInt(),
      category: CommitmentCategory.values.byName(json['category'] as String),
      isActive: json['isActive'] as bool? ?? true,
      paidMonths: (json['paidMonths'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toSet(),
    );
  }
}

String monthKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

extension CommitmentCategoryPresentation on CommitmentCategory {
  String get label => switch (this) {
    CommitmentCategory.housing => 'Housing',
    CommitmentCategory.utilities => 'Utilities',
    CommitmentCategory.transport => 'Transport',
    CommitmentCategory.insurance => 'Insurance',
    CommitmentCategory.subscription => 'Subscription',
    CommitmentCategory.loan => 'Loan',
    CommitmentCategory.other => 'Other',
  };

  IconData get icon => switch (this) {
    CommitmentCategory.housing => Icons.home_outlined,
    CommitmentCategory.utilities => Icons.bolt_outlined,
    CommitmentCategory.transport => Icons.directions_car_outlined,
    CommitmentCategory.insurance => Icons.health_and_safety_outlined,
    CommitmentCategory.subscription => Icons.subscriptions_outlined,
    CommitmentCategory.loan => Icons.account_balance_outlined,
    CommitmentCategory.other => Icons.receipt_long_outlined,
  };
}
