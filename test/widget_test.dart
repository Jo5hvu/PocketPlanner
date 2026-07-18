import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/app.dart';

void main() {
  testWidgets('app shell navigates between primary destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: PocketPlannerApp(initialLocation: '/home')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Your financial overview will appear here.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();

    expect(
      find.text('Income, expenses, and transfers will be listed here.'),
      findsOneWidget,
    );
  });
}
