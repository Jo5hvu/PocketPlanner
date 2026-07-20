import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/budgets/data/budgets_repository.dart';
import 'package:pocket_planner/features/budgets/models/budget_category.dart';
import 'package:pocket_planner/features/transactions/models/transaction_item.dart';

DateTime monthOnly(DateTime date) => DateTime(date.year, date.month);

final selectedBudgetMonthProvider =
    NotifierProvider<BudgetMonthNotifier, DateTime>(BudgetMonthNotifier.new);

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
    required String name,
    String? allocationId,
    String? accountId,
    String? savingsPocket,
  }) async {
    if (amountSen <= 0) throw ArgumentError.value(amountSen, 'amountSen');
    final normalizedMonth = monthOnly(month);
    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 80) {
      throw ArgumentError('Enter a valid budget name.');
    }
    final id = allocationId ?? DateTime.now().microsecondsSinceEpoch.toString();
    final replacement = BudgetAllocation(
      id: id,
      group: group,
      month: normalizedMonth,
      amountSen: amountSen,
      name: cleanName,
      accountId: accountId,
      savingsPocket: savingsPocket?.trim().isEmpty ?? true
          ? null
          : savingsPocket!.trim(),
    );
    final next = [
      for (final item in state)
        if (item.id != id) item,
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
  final allocations = ref
      .watch(budgetAllocationsProvider)
      .where(
        (item) =>
            item.month.year == month.year && item.month.month == month.month,
      );
  final budgets =
      allocations
          .map(
            (allocation) => BudgetCategory(allocation: allocation, spentSen: 0),
          )
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
  return budgets;
});
