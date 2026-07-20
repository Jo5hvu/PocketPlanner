import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/commitments/data/commitments_repository.dart';
import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';

final commitmentsRepositoryProvider = Provider<CommitmentsRepository>(
  (ref) => CommitmentsRepository(ref.watch(sharedPreferencesProvider)),
);

final commitmentsProvider =
    AsyncNotifierProvider<CommitmentsNotifier, List<MonthlyCommitment>>(
      CommitmentsNotifier.new,
    );

class CommitmentsNotifier extends AsyncNotifier<List<MonthlyCommitment>> {
  CommitmentsRepository get _repository =>
      ref.read(commitmentsRepositoryProvider);

  @override
  Future<List<MonthlyCommitment>> build() async =>
      List<MonthlyCommitment>.of(_repository.load(), growable: true);

  Future<void> add({
    required String name,
    required int amountSen,
    required int dueDay,
    required CommitmentCategory category,
  }) async {
    // Recover gracefully if an earlier version left the provider in an error
    // state. The repository loader is tolerant of malformed legacy entries.
    final previous = state.value ?? _repository.load();
    final item = MonthlyCommitment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      amountSen: amountSen,
      dueDay: dueDay,
      category: category,
    );
    final next = [...previous, item]
      ..sort((a, b) => a.dueDay.compareTo(b.dueDay));
    state = await AsyncValue.guard(() async {
      await _repository.save(next);
      return next;
    });
  }

  Future<void> toggle(MonthlyCommitment item) async {
    final next = [
      for (final candidate in state.requireValue)
        if (candidate.id == item.id)
          candidate.copyWith(isActive: !candidate.isActive)
        else
          candidate,
    ];
    state = await AsyncValue.guard(() async {
      await _repository.save(next);
      return next;
    });
  }

  Future<void> togglePaid(MonthlyCommitment item, DateTime month) async {
    final paidMonths = {...item.paidMonths};
    final key = monthKey(month);
    if (!paidMonths.add(key)) paidMonths.remove(key);
    final next = [
      for (final candidate in state.requireValue)
        if (candidate.id == item.id)
          candidate.copyWith(paidMonths: paidMonths)
        else
          candidate,
    ];
    state = await AsyncValue.guard(() async {
      await _repository.save(next);
      return next;
    });
  }

  Future<void> updateCommitment({
    required MonthlyCommitment commitment,
    required String name,
    required int amountSen,
    required int dueDay,
    required CommitmentCategory category,
  }) async {
    final next = [
      for (final candidate in state.requireValue)
        if (candidate.id == commitment.id)
          candidate.copyWith(
            name: name.trim(),
            amountSen: amountSen,
            dueDay: dueDay,
            category: category,
          )
        else
          candidate,
    ]..sort((a, b) => a.dueDay.compareTo(b.dueDay));
    state = await AsyncValue.guard(() async {
      await _repository.save(next);
      return next;
    });
  }

  Future<void> remove(MonthlyCommitment item) async {
    final next = state.requireValue
        .where((candidate) => candidate.id != item.id)
        .toList();
    state = await AsyncValue.guard(() async {
      await _repository.save(next);
      return next;
    });
  }
}

final commitmentsSummaryProvider =
    Provider<
      AsyncValue<({int count, int totalSen, int paidCount, int paidSen})>
    >((ref) {
      return ref.watch(commitmentsProvider).whenData((items) {
        final active = items.where((item) => item.isActive);
        final now = DateTime.now();
        final paid = active.where((item) => item.isPaidFor(now));
        return (
          count: active.length,
          totalSen: active.fold<int>(0, (sum, item) => sum + item.amountSen),
          paidCount: paid.length,
          paidSen: paid.fold<int>(0, (sum, item) => sum + item.amountSen),
        );
      });
    });
