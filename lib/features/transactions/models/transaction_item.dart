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
  });
  final String id;
  final String title;
  final String account;
  final DateTime date;
  final double amount;
  final TransactionKind kind;
  final IconData icon;
  final SpendingGroup? spendingGroup;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'account': account,
    'date': date.toIso8601String(),
    'amount': amount,
    'kind': kind.name,
    'spendingGroup': spendingGroup?.name,
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String,
      account: json['account'] as String,
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
      kind: TransactionKind.values.byName(json['kind'] as String),
      spendingGroup: json['spendingGroup'] == null
          ? null
          : SpendingGroup.values.byName(json['spendingGroup'] as String),
      icon: switch (TransactionKind.values.byName(json['kind'] as String)) {
        TransactionKind.income => Icons.south_rounded,
        TransactionKind.expense => Icons.north_rounded,
        TransactionKind.investment => Icons.trending_up_rounded,
        TransactionKind.transfer => Icons.swap_horiz_rounded,
      },
    );
  }
}
