import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/accounts/models/financial_account.dart';
import 'package:pocket_planner/features/accounts/providers/accounts_provider.dart';
import 'package:pocket_planner/features/accounts/screens/accounts_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('accounts screen shows the starter portfolio', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: AccountsScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('My money'), findsOneWidget);
    expect(find.text('RYT'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Moomoo'), 300);
    expect(find.text('Moomoo'), findsOneWidget);
  });

  testWidgets('account form closes without controller or overflow errors', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: AccountsScreen()),
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Add account'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Account name'),
      'Test',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Current balance / value'),
      '100.00',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add account'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Test'), findsOneWidget);
  });

  test('account balances persist in sen and calculate net worth', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    await container
        .read(accountsProvider.notifier)
        .add(
          name: 'New savings account',
          type: FinancialAccountType.bank,
          balanceSen: 12345,
        );

    expect(container.read(totalNetWorthSenProvider), 12345);
    expect(container.read(accountsProvider).last.name, 'New savings account');
  });
}
