import 'dart:convert';

import 'package:pocket_planner/features/commitments/models/monthly_commitment.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommitmentsRepository {
  CommitmentsRepository(this._preferences);

  final SharedPreferences _preferences;
  static const _key = 'monthly_commitments_v1';

  List<MonthlyCommitment> load() {
    final value = _preferences.getString(_key);
    if (value == null) return [];
    try {
      final decoded = jsonDecode(value);
      if (decoded is! List<dynamic>) return [];
      final commitments = <MonthlyCommitment>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        try {
          commitments.add(MonthlyCommitment.fromJson(item));
        } on Object {
          // Ignore obsolete or partially written entries without preventing
          // the rest of the user's commitments from loading.
        }
      }
      return commitments;
    } on Object {
      return [];
    }
  }

  Future<void> save(List<MonthlyCommitment> commitments) =>
      _preferences.setString(
        _key,
        jsonEncode(commitments.map((item) => item.toJson()).toList()),
      );
}
