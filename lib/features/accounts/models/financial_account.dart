enum FinancialAccountType { bank, eWallet, investment }

extension FinancialAccountTypeLabel on FinancialAccountType {
  String get label => switch (this) {
    FinancialAccountType.bank => 'Bank accounts',
    FinancialAccountType.eWallet => 'E-wallets',
    FinancialAccountType.investment => 'Investments',
  };
}

class FinancialAccount {
  const FinancialAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.balanceSen,
  });

  final String id;
  final String name;
  final FinancialAccountType type;
  final int balanceSen;

  FinancialAccount copyWith({
    String? name,
    FinancialAccountType? type,
    int? balanceSen,
  }) => FinancialAccount(
    id: id,
    name: name ?? this.name,
    type: type ?? this.type,
    balanceSen: balanceSen ?? this.balanceSen,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'balanceSen': balanceSen,
  };

  factory FinancialAccount.fromJson(Map<String, dynamic> json) =>
      FinancialAccount(
        id: json['id'] as String,
        name: json['name'] as String,
        type: FinancialAccountType.values.byName(json['type'] as String),
        balanceSen: (json['balanceSen'] as num).toInt(),
      );
}
