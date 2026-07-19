import 'package:pocket_planner/features/notifications/models/notification_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationPreferencesRepository {
  NotificationPreferencesRepository(this._preferences);
  final SharedPreferences _preferences;

  static const _enabled = 'notification_master_enabled_v2';
  static const _budgets = 'notification_budget_alerts';
  static const _commitments = 'notification_commitment_reminders';
  static const _goals = 'notification_goal_updates';
  static const _system = 'notification_system_alerts';

  NotificationPreferences load() => NotificationPreferences(
    enabled: _preferences.getBool(_enabled) ?? false,
    budgetAlerts: _preferences.getBool(_budgets) ?? true,
    commitmentReminders: _preferences.getBool(_commitments) ?? true,
    goalUpdates: _preferences.getBool(_goals) ?? true,
    systemAlerts: _preferences.getBool(_system) ?? true,
  );

  Future<void> save(NotificationPreferences value) async {
    await Future.wait([
      _preferences.setBool(_enabled, value.enabled),
      _preferences.setBool(_budgets, value.budgetAlerts),
      _preferences.setBool(_commitments, value.commitmentReminders),
      _preferences.setBool(_goals, value.goalUpdates),
      _preferences.setBool(_system, value.systemAlerts),
    ]);
  }
}
