import 'dart:convert';

import 'package:pocket_planner/features/goals/models/financial_goal.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoalsRepository {
  GoalsRepository(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'financial_goals_v1';

  List<FinancialGoal> load() {
    final stored = _preferences.getString(_key);
    if (stored == null) return [];
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! List<dynamic>) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FinancialGoal.fromJson)
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> save(List<FinancialGoal> goals) => _preferences.setString(
    _key,
    jsonEncode(goals.map((goal) => goal.toJson()).toList()),
  );
}
