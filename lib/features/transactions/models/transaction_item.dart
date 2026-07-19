import 'package:flutter/material.dart';

enum TransactionKind { income, expense, investment, transfer }

enum SpendingGroup { needs, wants, savings, investments }

class TransactionItem {
  const TransactionItem({
    this.id = '',
    required this.title,
    required this.account,
    required this.date,
    required this.amount,
    required this.kind,
    required this.icon,
    this.spendingGroup,
    this.categoryId,
  });
  final String id;
  final String title;
  final String account;
  final DateTime date;
  final double amount;
  int get amountSen => (amount * 100).round();
  final TransactionKind kind;
  final IconData icon;
  final SpendingGroup? spendingGroup;
  final String? categoryId;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'account': account,
    'date': date.toIso8601String(),
    'amountSen': amountSen,
    'kind': kind.name,
    'spendingGroup': spendingGroup?.name,
    'categoryId': categoryId,
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String,
      account: json['account'] as String,
      date: DateTime.parse(json['date'] as String),
      amount: json['amountSen'] != null
          ? (json['amountSen'] as num).toInt() / 100
          : (json['amount'] as num).toDouble(),
      kind: TransactionKind.values.byName(json['kind'] as String),
      spendingGroup: json['spendingGroup'] == null
          ? null
          : SpendingGroup.values.byName(json['spendingGroup'] as String),
      categoryId: json['categoryId'] as String?,
      icon: switch (TransactionKind.values.byName(json['kind'] as String)) {
        TransactionKind.income => Icons.south_rounded,
        TransactionKind.expense => Icons.north_rounded,
        TransactionKind.investment => Icons.trending_up_rounded,
        TransactionKind.transfer => Icons.swap_horiz_rounded,
      },
    );
  }
}
