import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/goals/data/goals_repository.dart';
import 'package:pocket_planner/features/goals/models/financial_goal.dart';

final goalsRepositoryProvider = Provider<GoalsRepository>(
  (ref) => GoalsRepository(ref.watch(sharedPreferencesProvider)),
);

final goalsProvider = NotifierProvider<GoalsNotifier, List<FinancialGoal>>(
  GoalsNotifier.new,
);

class GoalsNotifier extends Notifier<List<FinancialGoal>> {
  GoalsRepository get _repository => ref.read(goalsRepositoryProvider);

  @override
  List<FinancialGoal> build() => _sorted(_repository.load());

  Future<void> add({
    required String name,
    required int targetSen,
    required int startingSen,
    required GoalType type,
    DateTime? targetDate,
  }) async {
    if (name.trim().isEmpty || targetSen <= 0 || startingSen < 0) {
      throw ArgumentError('Invalid financial goal.');
    }
    final goal = FinancialGoal(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      currentSen: startingSen,
      targetSen: targetSen,
      type: type,
      createdAt: DateTime.now(),
      targetDate: targetDate,
    );
    await _commit([...state, goal]);
  }

  Future<void> update({
    required FinancialGoal goal,
    required String name,
    required int targetSen,
    required GoalType type,
    DateTime? targetDate,
  }) async {
    if (name.trim().isEmpty || targetSen <= 0) throw ArgumentError('Invalid financial goal.');
    await _commit([
      for (final item in state)
        if (item.id == goal.id)
          item.copyWith(
            name: name.trim(),
            targetSen: targetSen,
            type: type,
            targetDate: targetDate,
            clearTargetDate: targetDate == null,
          )
        else
          item,
    ]);
  }

  Future<void> contribute(FinancialGoal goal, int amountSen) async {
    if (amountSen <= 0) throw ArgumentError.value(amountSen, 'amountSen');
    await _commit([
      for (final item in state)
        if (item.id == goal.id)
          item.copyWith(currentSen: item.currentSen + amountSen)
        else
          item,
    ]);
  }

  Future<void> remove(FinancialGoal goal) =>
      _commit(state.where((item) => item.id != goal.id).toList());

  Future<void> _commit(List<FinancialGoal> next) async {
    final sorted = _sorted(next);
    await _repository.save(sorted);
    state = sorted;
  }

  List<FinancialGoal> _sorted(List<FinancialGoal> goals) => [...goals]..sort((a, b) {
    if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
    final aDate = a.targetDate;
    final bDate = b.targetDate;
    if (aDate == null && bDate == null) return a.createdAt.compareTo(b.createdAt);
    if (aDate == null) return 1;
    if (bDate == null) return -1;
    return aDate.compareTo(bDate);
  });
}
