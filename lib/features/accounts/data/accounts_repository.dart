import 'dart:convert';

import 'package:pocket_planner/features/accounts/models/financial_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountsRepository {
  AccountsRepository(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'financial_accounts_v1';

  List<FinancialAccount> load() {
    final value = _preferences.getString(_key);
    if (value == null) return _starterAccounts;
    try {
      return (jsonDecode(value) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(FinancialAccount.fromJson)
          .toList();
    } on Object {
      return _starterAccounts;
    }
  }

  Future<void> save(List<FinancialAccount> accounts) => _preferences.setString(
    _key,
    jsonEncode(accounts.map((account) => account.toJson()).toList()),
  );

  static const _starterAccounts = <FinancialAccount>[
    FinancialAccount(
      id: 'ryt',
      name: 'RYT',
      type: FinancialAccountType.bank,
      balanceSen: 0,
    ),
    FinancialAccount(
      id: 'cimb',
      name: 'CIMB',
      type: FinancialAccountType.bank,
      balanceSen: 0,
    ),
    FinancialAccount(
      id: 'maybank',
      name: 'Maybank',
      type: FinancialAccountType.bank,
      balanceSen: 0,
    ),
    FinancialAccount(
      id: 'tng',
      name: 'TNG',
      type: FinancialAccountType.eWallet,
      balanceSen: 0,
    ),
    FinancialAccount(
      id: 'asb',
      name: 'ASB',
      type: FinancialAccountType.investment,
      balanceSen: 0,
    ),
    FinancialAccount(
      id: 'miga',
      name: 'MIGA',
      type: FinancialAccountType.investment,
      balanceSen: 0,
    ),
    FinancialAccount(
      id: 'moomoo',
      name: 'Moomoo',
      type: FinancialAccountType.investment,
      balanceSen: 0,
    ),
  ];
}
