import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/accounts/data/accounts_repository.dart';
import 'package:pocket_planner/features/accounts/models/financial_account.dart';

final accountsRepositoryProvider = Provider(
  (ref) => AccountsRepository(ref.watch(sharedPreferencesProvider)),
);

final accountsProvider =
    NotifierProvider<AccountsNotifier, List<FinancialAccount>>(
      AccountsNotifier.new,
    );

class AccountsNotifier extends Notifier<List<FinancialAccount>> {
  AccountsRepository get _repository => ref.read(accountsRepositoryProvider);

  @override
  List<FinancialAccount> build() => _repository.load();

  Future<void> add({
    required String name,
    required FinancialAccountType type,
    required int balanceSen,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 100) {
      throw ArgumentError('Enter a valid account name.');
    }
    if (balanceSen < 0) {
      throw ArgumentError('Balance cannot be negative.');
    }
    final next = [
      ...state,
      FinancialAccount(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: cleanName,
        type: type,
        balanceSen: balanceSen,
      ),
    ];
    await _repository.save(next);
    state = next;
  }

  Future<void> update(FinancialAccount account) async {
    if (account.name.trim().isEmpty || account.balanceSen < 0) {
      throw ArgumentError('Invalid account details.');
    }
    final next = [
      for (final item in state)
        if (item.id == account.id) account else item,
    ];
    await _repository.save(next);
    state = next;
  }

  Future<void> updateBalances(Map<String, int> balancesSen) async {
    if (balancesSen.values.any((value) => value < 0)) {
      throw ArgumentError('Balances cannot be negative.');
    }
    final next = [
      for (final account in state)
        account.copyWith(
          balanceSen: balancesSen[account.id] ?? account.balanceSen,
        ),
    ];
    await _repository.save(next);
    state = next;
  }
}

final totalNetWorthSenProvider = Provider<int>(
  (ref) => ref
      .watch(accountsProvider)
      .fold(0, (sum, account) => sum + account.balanceSen),
);
