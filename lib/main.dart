import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/app.dart';
import 'package:pocket_planner/core/config/app_environment.dart';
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
  final onboardingComplete =
      preferences.getBool('onboarding_complete') ?? false;
  final hasSession =
      AppEnvironment.hasSupabaseConfig &&
      Supabase.instance.client.auth.currentSession != null;
  final initialLocation = !onboardingComplete
      ? '/onboarding'
      : hasSession
      ? '/home'
      : '/login';

  runApp(
    ProviderScope(child: PocketPlannerApp(initialLocation: initialLocation)),
  );
}
