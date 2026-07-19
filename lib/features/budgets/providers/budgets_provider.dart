import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/budgets/data/budgets_repository.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:pocket_planner/features/transactions/providers/transactions_provider.dart';

DateTime monthOnly(DateTime date) => DateTime(date.year, date.month);

final selectedBudgetMonthProvider = NotifierProvider<BudgetMonthNotifier, DateTime>(
  BudgetMonthNotifier.new,
);

class BudgetMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => monthOnly(DateTime.now());
  void previous() => state = DateTime(state.year, state.month - 1);
  void next() => state = DateTime(state.year, state.month + 1);
  void current() => state = monthOnly(DateTime.now());
}

final budgetsRepositoryProvider = Provider<BudgetsRepository>(
  (ref) => BudgetsRepository(ref.watch(sharedPreferencesProvider)),
);

final budgetAllocationsProvider =
    NotifierProvider<BudgetAllocationsNotifier, List<BudgetAllocation>>(
      BudgetAllocationsNotifier.new,
    );

class BudgetAllocationsNotifier extends Notifier<List<BudgetAllocation>> {
  BudgetsRepository get _repository => ref.read(budgetsRepositoryProvider);

  @override
  List<BudgetAllocation> build() => _repository.load();

  Future<void> saveAllocation({
    required SpendingGroup group,
    required DateTime month,
    required int amountSen,
  }) async {
    if (amountSen <= 0) throw ArgumentError.value(amountSen, 'amountSen');
    final normalizedMonth = monthOnly(month);
    final existing = state.where(
      (item) => item.group == group && item.month == normalizedMonth,
    );
    final id = existing.isEmpty
        ? DateTime.now().microsecondsSinceEpoch.toString()
        : existing.first.id;
    final replacement = BudgetAllocation(
      id: id,
      group: group,
      month: normalizedMonth,
      amountSen: amountSen,
    );
    final next = [
      for (final item in state)
        if (!(item.group == group && item.month == normalizedMonth)) item,
      replacement,
    ];
    await _repository.save(next);
    state = next;
  }

  Future<void> remove(BudgetAllocation allocation) async {
    final next = state.where((item) => item.id != allocation.id).toList();
    await _repository.save(next);
    state = next;
  }
}

final budgetsProvider = Provider<List<BudgetCategory>>((ref) {
  final month = ref.watch(selectedBudgetMonthProvider);
  final allocations = ref.watch(budgetAllocationsProvider).where(
    (item) => item.month.year == month.year && item.month.month == month.month,
  );
  final transactions = ref.watch(transactionsProvider).where(
    (item) =>
        item.date.year == month.year &&
        item.date.month == month.month &&
        item.amountSen < 0 &&
        item.kind != TransactionKind.transfer,
  );

  int spentFor(SpendingGroup group) => transactions
      .where((item) => _effectiveGroup(item) == group)
      .fold<int>(0, (sum, item) => sum + item.amountSen.abs());

  final budgets = allocations
      .map((allocation) => BudgetCategory(
            allocation: allocation,
            spentSen: spentFor(allocation.group),
          ))
      .toList()
    ..sort((a, b) => a.group.index.compareTo(b.group.index));
  return budgets;
});

SpendingGroup _effectiveGroup(TransactionItem item) {
  if (item.spendingGroup != null) return item.spendingGroup!;
  if (item.kind == TransactionKind.investment) return SpendingGroup.investments;
  return SpendingGroup.needs;
}
