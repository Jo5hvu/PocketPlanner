import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/transactions/data/transaction_repository.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(sharedPreferencesProvider)),
);

final transactionsProvider =
    NotifierProvider<TransactionsNotifier, List<TransactionItem>>(
      TransactionsNotifier.new,
    );

class TransactionsNotifier extends Notifier<List<TransactionItem>> {
  TransactionRepository get _repository =>
      ref.read(transactionRepositoryProvider);

  @override
  List<TransactionItem> build() => _repository.load() ?? const [];

  Future<void> add({
    required String title,
    required String account,
    required double amount,
    required TransactionKind kind,
    String? categoryId,
    SpendingGroup? spendingGroup,
    required DateTime date,
  }) async {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Must be finite and positive',
      );
    }
    final amountSen = (amount * 100).round();
    if (amountSen <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be at least RM 0.01');
    }
    final signedAmountSen = kind == TransactionKind.income
        ? amountSen
        : -amountSen;
    final item = TransactionItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      account: account.trim(),
      date: date,
      amount: signedAmountSen / 100,
      kind: kind,
      categoryId: categoryId,
      spendingGroup: spendingGroup,
      icon: _iconFor(kind),
    );
    state = [item, ...state];
    await _repository.save(state);
  }

  Future<void> remove(TransactionItem item) async {
    state = state
        .where(
          (candidate) => !identical(candidate, item) && candidate.id != item.id,
        )
        .toList();
    await _repository.save(state);
  }

  IconData _iconFor(TransactionKind kind) => switch (kind) {
    TransactionKind.income => Icons.south_rounded,
    TransactionKind.expense => Icons.north_rounded,
    TransactionKind.investment => Icons.trending_up_rounded,
    TransactionKind.transfer => Icons.swap_horiz_rounded,
  };
}

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionKind?>(
      TransactionFilterNotifier.new,
    );

class TransactionFilterNotifier extends Notifier<TransactionKind?> {
  @override
  TransactionKind? build() => null;
  void select(TransactionKind? value) => state = value;
}

final filteredTransactionsProvider = Provider<List<TransactionItem>>((ref) {
  final filter = ref.watch(transactionFilterProvider);
  final now = DateTime.now();
  final items = ref
      .watch(transactionsProvider)
      .where(
        (item) => item.date.year == now.year && item.date.month == now.month,
      )
      .toList();
  return filter == null
      ? items
      : items.where((item) => item.kind == filter).toList();
});

final transactionTotalsProvider = Provider<({double income, double expenses})>((
  ref,
) {
  final now = DateTime.now();
  final items = ref
      .watch(transactionsProvider)
      .where(
        (item) => item.date.year == now.year && item.date.month == now.month,
      );
  final incomeSen = items
      .where((item) => item.kind == TransactionKind.income)
      .fold<int>(0, (sum, item) => sum + item.amountSen);
  final expensesSen = items
      .where(
        (item) =>
            item.kind == TransactionKind.expense ||
            item.kind == TransactionKind.investment,
      )
      .fold<int>(0, (sum, item) => sum + item.amountSen.abs());
  return (income: incomeSen / 100, expenses: expensesSen / 100);
});
