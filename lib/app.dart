import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/routing/app_router.dart';
import 'package:pocket_planner/core/theme/app_theme.dart';
import 'package:pocket_planner/core/theme/providers/theme_mode_provider.dart';

class PocketPlannerApp extends ConsumerStatefulWidget {
  const PocketPlannerApp({required this.initialLocation, super.key});

  final String initialLocation;

  @override
  ConsumerState<PocketPlannerApp> createState() => _PocketPlannerAppState();
}

class _PocketPlannerAppState extends ConsumerState<PocketPlannerApp> {
  late final _router = createAppRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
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
    );
  }
}
