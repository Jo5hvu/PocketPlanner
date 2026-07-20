class MonthlyMoneyPlan {
  const MonthlyMoneyPlan({
    required this.month,
    this.salarySen = 0,
    this.sideIncomeSen = 0,
    this.allowancesSen = 0,
    this.accountAllocationsSen = const {},
  });

  final DateTime month;
  final int salarySen;
  final int sideIncomeSen;
  final int allowancesSen;
  final Map<String, int> accountAllocationsSen;

  int get totalIncomeSen => salarySen + sideIncomeSen + allowancesSen;
  int get totalAllocatedSen =>
      accountAllocationsSen.values.fold(0, (sum, value) => sum + value);
  int get unallocatedSen => totalIncomeSen - totalAllocatedSen;

  Map<String, Object> toJson() => {
    'month': DateTime(month.year, month.month).toIso8601String(),
    'salarySen': salarySen,
    'sideIncomeSen': sideIncomeSen,
    'allowancesSen': allowancesSen,
    'accountAllocationsSen': accountAllocationsSen,
  };

  factory MonthlyMoneyPlan.fromJson(Map<String, dynamic> json) =>
      MonthlyMoneyPlan(
        month: DateTime.parse(json['month'] as String),
        salarySen: (json['salarySen'] as num? ?? 0).toInt(),
        sideIncomeSen: (json['sideIncomeSen'] as num? ?? 0).toInt(),
        allowancesSen: (json['allowancesSen'] as num? ?? 0).toInt(),
        accountAllocationsSen:
            (json['accountAllocationsSen'] as Map<String, dynamic>? ?? const {})
                .map((key, value) => MapEntry(key, (value as num).toInt())),
      );
}
