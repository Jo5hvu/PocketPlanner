import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/home_widget/data/monthly_budget_home_widget_service.dart';
import 'package:pocket_planner/features/home_widget/models/monthly_budget_widget_data.dart';
import 'package:pocket_planner/features/home_widget/providers/monthly_budget_widget_provider.dart';

class MonthlyBudgetWidgetCoordinator extends ConsumerStatefulWidget {
  const MonthlyBudgetWidgetCoordinator({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MonthlyBudgetWidgetCoordinator> createState() =>
      _MonthlyBudgetWidgetCoordinatorState();
}

class _MonthlyBudgetWidgetCoordinatorState
    extends ConsumerState<MonthlyBudgetWidgetCoordinator>
    with WidgetsBindingObserver {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _scheduleSync(MonthlyBudgetWidgetData data) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => MonthlyBudgetHomeWidgetService.update(data),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleSync(ref.read(monthlyBudgetWidgetDataProvider));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      monthlyBudgetWidgetDataProvider,
      (_, next) => _scheduleSync(next),
    );
    _scheduleSync(ref.watch(monthlyBudgetWidgetDataProvider));
    return widget.child;
  }
}
