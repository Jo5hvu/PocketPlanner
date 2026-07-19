import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pocket_planner/core/design/app_tokens.dart';
import 'package:pocket_planner/core/utils/currency_formatter.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({required this.transaction, super.key});
  final TransactionItem transaction;

  Color _color() => switch (transaction.kind) {
    TransactionKind.income => AppColors.income,
    TransactionKind.expense => AppColors.expense,
    TransactionKind.investment => AppColors.blue,
    TransactionKind.transfer => AppColors.purple,
  };

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: color.withValues(alpha: .12),
            foregroundColor: color,
            child: Icon(transaction.icon, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.account,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${transaction.amount > 0 ? '+' : '-'}${formatRinggit(transaction.amount.abs())}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: transaction.amount > 0
                      ? AppColors.income
                      : AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('d MMM yyyy').format(transaction.date),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
