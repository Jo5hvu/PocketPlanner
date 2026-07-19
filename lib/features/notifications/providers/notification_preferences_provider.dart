import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';
import 'package:pocket_planner/features/notifications/data/notification_preferences_repository.dart';
import 'package:pocket_planner/features/notifications/data/notification_service.dart';
import 'package:pocket_planner/features/notifications/models/notification_preferences.dart';

final notificationPreferencesRepositoryProvider = Provider(
  (ref) => NotificationPreferencesRepository(ref.watch(sharedPreferencesProvider)),
);

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
      NotificationPreferencesNotifier.new,
    );

class NotificationPreferencesNotifier extends Notifier<NotificationPreferences> {
  NotificationPreferencesRepository get _repository =>
      ref.read(notificationPreferencesRepositoryProvider);

  @override
  NotificationPreferences build() => _repository.load();

  Future<bool> setEnabled(bool enabled) async {
    if (enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return false;
    } else {
      await NotificationService.instance.cancelAll();
    }
    await _commit(state.copyWith(enabled: enabled));
    return true;
  }

  Future<void> setBudgetAlerts(bool value) =>
      _commit(state.copyWith(budgetAlerts: value));
  Future<void> setCommitmentReminders(bool value) =>
      _commit(state.copyWith(commitmentReminders: value));
  Future<void> setGoalUpdates(bool value) =>
      _commit(state.copyWith(goalUpdates: value));
  Future<void> setSystemAlerts(bool value) =>
      _commit(state.copyWith(systemAlerts: value));

  Future<void> _commit(NotificationPreferences next) async {
    await _repository.save(next);
    state = next;
  }
}
