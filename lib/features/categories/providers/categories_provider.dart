import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/categories/data/categories_repository.dart';
import 'package:pocket_planner/features/categories/models/financial_category.dart';

final categoriesRepositoryProvider = Provider(
  (ref) => CategoriesRepository(ref.watch(sharedPreferencesProvider)),
);
final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<FinancialCategory>>(
      CategoriesNotifier.new,
    );

class CategoriesNotifier extends AsyncNotifier<List<FinancialCategory>> {
  CategoriesRepository get _repository =>
      ref.read(categoriesRepositoryProvider);
  @override
  Future<List<FinancialCategory>> build() => _repository.load();

  Future<void> save(FinancialCategory category) async {
    final current = state.value ?? [];
    if (category.name.trim().isEmpty || category.name.trim().length > 80) {
      throw ArgumentError('Category name must be 1–80 characters.');
    }
    if (current.any(
      (e) =>
          e.id != category.id &&
          e.name.toLowerCase() == category.name.trim().toLowerCase() &&
          e.type == category.type,
    )) {
      throw ArgumentError('A category with this name and type already exists.');
    }
    final saved = await _repository.save(category);
    state = AsyncData(
      [...current.where((e) => e.id != category.id), saved]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
    );
  }

  Future<void> archive(FinancialCategory category) =>
      save(category.copyWith(isArchived: !category.isArchived));

  Future<void> reorder(int oldIndex, int newIndex) async {
    final current = [...state.requireValue.where((e) => !e.isArchived)];
    final moved = current.removeAt(oldIndex);
    current.insert(newIndex, moved);
    final reordered = [
      for (var i = 0; i < current.length; i++)
        current[i].copyWith(sortOrder: i),
    ];
    state = AsyncData([
      ...reordered,
      ...state.requireValue.where((e) => e.isArchived),
    ]);
    await _repository.saveOrder(state.requireValue);
  }
}

final activeCategoriesProvider = Provider<AsyncValue<List<FinancialCategory>>>(
  (ref) => ref
      .watch(categoriesProvider)
      .whenData((items) => items.where((e) => !e.isArchived).toList()),
);
