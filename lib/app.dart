import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/routing/app_router.dart';
import 'package:pocket_planner/core/theme/app_theme.dart';
import 'package:pocket_planner/core/theme/providers/theme_mode_provider.dart';
import 'package:pocket_planner/features/security/widgets/app_lock_gate.dart';
import 'package:pocket_planner/features/notifications/widgets/notification_coordinator.dart';
import 'package:pocket_planner/features/notifications/data/notification_service.dart';
import 'package:pocket_planner/features/home_widget/widgets/monthly_budget_widget_coordinator.dart';

class PocketPlannerApp extends ConsumerStatefulWidget {
  const PocketPlannerApp({required this.initialLocation, super.key});

  final String initialLocation;

  @override
  ConsumerState<PocketPlannerApp> createState() => _PocketPlannerAppState();
}

class _PocketPlannerAppState extends ConsumerState<PocketPlannerApp> {
  late final _router = createAppRouter(initialLocation: widget.initialLocation);

  @override
  void initState() {
    super.initState();
    NotificationService.instance.selectedPayload.addListener(
      _openNotificationDestination,
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openNotificationDestination(),
    );
  }

  void _openNotificationDestination() {
    final service = NotificationService.instance;
    final payload = service.selectedPayload.value;
    if (payload == null) return;
    service.clearSelectedPayload();
    if (payload.startsWith('budget:')) {
      _router.push('/budgets');
    } else if (payload.startsWith('commitment:')) {
      _router.push('/commitments');
    } else if (payload.startsWith('goal:')) {
      _router.go('/goals');
    } else if (payload == 'system:security') {
      _router.push('/security');
    } else {
      _router.push('/notifications');
    }
  }

  @override
  void dispose() {
    NotificationService.instance.selectedPayload.removeListener(
      _openNotificationDestination,
    );
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Pocket Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: _router,
      builder: (context, child) => MonthlyBudgetWidgetCoordinator(
        child: NotificationCoordinator(child: AppLockGate(child: child!)),
      ),
    );
  }
}
