import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/app.dart';
import 'package:pocket_planner/core/config/app_environment.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/notifications/data/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppEnvironment.hasSupabaseConfig) {
    await Supabase.initialize(
      url: AppEnvironment.supabaseUrl,
      publishableKey: AppEnvironment.supabaseAnonKey,
    );
  }
  final preferences = await SharedPreferences.getInstance();
  try {
    await NotificationService.instance.initialize();
  } on Object {
    // Unsupported notification services must not prevent the app from opening.
  }
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const PocketPlannerApp(initialLocation: '/home'),
    ),
  );
}
