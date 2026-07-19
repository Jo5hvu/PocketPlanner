import 'dart:convert';

import 'package:pocket_planner/features/budgets/models/budget_category.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BudgetsRepository {
  BudgetsRepository(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'monthly_budget_allocations_v1';

  List<BudgetAllocation> load() {
    final stored = _preferences.getString(_key);
    if (stored == null) return [];
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! List<dynamic>) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BudgetAllocation.fromJson)
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> save(List<BudgetAllocation> allocations) =>
      _preferences.setString(
        _key,
        jsonEncode(allocations.map((item) => item.toJson()).toList()),
      );
}
