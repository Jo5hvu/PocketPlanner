import 'dart:convert';

import 'package:pocket_planner/features/monthly_plan/models/monthly_money_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MonthlyPlanRepository {
  MonthlyPlanRepository(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'monthly_money_plans_v1';

  List<MonthlyMoneyPlan> load() {
    try {
      final raw = _preferences.getString(_key);
      if (raw == null) return [];
      return (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(MonthlyMoneyPlan.fromJson)
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> save(List<MonthlyMoneyPlan> plans) => _preferences.setString(
    _key,
    jsonEncode(plans.map((plan) => plan.toJson()).toList()),
  );
}
