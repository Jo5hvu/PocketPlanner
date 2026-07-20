import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/monthly_plan/data/monthly_plan_repository.dart';
import 'package:pocket_planner/features/monthly_plan/models/monthly_money_plan.dart';

final monthlyPlanRepositoryProvider = Provider(
  (ref) => MonthlyPlanRepository(ref.watch(sharedPreferencesProvider)),
);
final monthlyPlansProvider =
    NotifierProvider<MonthlyPlansNotifier, List<MonthlyMoneyPlan>>(
      MonthlyPlansNotifier.new,
    );

class MonthlyPlansNotifier extends Notifier<List<MonthlyMoneyPlan>> {
  MonthlyPlanRepository get _repository =>
      ref.read(monthlyPlanRepositoryProvider);
  @override
  List<MonthlyMoneyPlan> build() => _repository.load();

  Future<void> savePlan(MonthlyMoneyPlan plan) async {
    if (plan.totalIncomeSen < 0 ||
        plan.accountAllocationsSen.values.any((value) => value < 0)) {
      throw ArgumentError('Money values cannot be negative.');
    }
    final next = [
      for (final item in state)
        if (item.month.year != plan.month.year ||
            item.month.month != plan.month.month)
          item,
      plan,
    ];
    await _repository.save(next);
    state = next;
  }
}

final currentMonthlyPlanProvider = Provider<MonthlyMoneyPlan>((ref) {
  final now = DateTime.now();
  return ref
          .watch(monthlyPlansProvider)
          .where(
            (plan) =>
                plan.month.year == now.year && plan.month.month == now.month,
          )
          .firstOrNull ??
      MonthlyMoneyPlan(month: DateTime(now.year, now.month));
});
