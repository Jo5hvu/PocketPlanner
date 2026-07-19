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
}
