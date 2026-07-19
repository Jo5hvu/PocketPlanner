import 'dart:convert';

import 'package:pocket_planner/features/transactions/models/transaction_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransactionRepository {
  TransactionRepository(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'local_transactions_v1';

  List<TransactionItem>? load() {
    final value = _preferences.getString(_key);
    if (value == null) return null;
    try {
      final decoded = jsonDecode(value) as List<dynamic>;
      return decoded
          .map((item) => TransactionItem.fromJson(item as Map<String, dynamic>))
          .where((item) => !item.id.startsWith('seed-'))
          .toList();
    } on Object {
      return null;
    }
  }

  Future<void> save(List<TransactionItem> transactions) =>
      _preferences.setString(
        _key,
        jsonEncode(transactions.map((item) => item.toJson()).toList()),
      );
}
