import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/app.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app shell navigates between primary destinations', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const PocketPlannerApp(initialLocation: '/home'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RM 0.00'), findsWidgets);
    expect(find.text('Spending Overview'), findsOneWidget);

    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('add transaction form resets after a successful save', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const PocketPlannerApp(initialLocation: '/add'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '12.50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Lunch',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Account'),
      'Cash',
    );
    final saveButton = find.widgetWithText(FilledButton, 'Save transaction');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Lunch'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Save transaction'), findsOneWidget);
    expect(find.text('Lunch'), findsNothing);
    expect(find.text('12.50'), findsNothing);
  });
}
