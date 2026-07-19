import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/features/security/data/security_repository.dart';
import 'package:pocket_planner/features/security/models/security_settings.dart';
import 'package:pocket_planner/features/notifications/data/notification_service.dart';
import 'package:pocket_planner/features/notifications/providers/notification_preferences_provider.dart';

final securityRepositoryProvider = Provider((ref) => SecurityRepository());

final securitySettingsProvider =
    AsyncNotifierProvider<SecuritySettingsNotifier, SecuritySettings>(
      SecuritySettingsNotifier.new,
    );

final appUnlockedProvider = NotifierProvider<AppUnlockedNotifier, bool>(
  AppUnlockedNotifier.new,
);

class AppUnlockedNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void unlock() => state = true;
  void lock() => state = false;
}

class SecuritySettingsNotifier extends AsyncNotifier<SecuritySettings> {
  SecurityRepository get _repository => ref.read(securityRepositoryProvider);

  @override
  Future<SecuritySettings> build() => _repository.load();

  Future<bool> enableAppLock() async {
    final current = state.requireValue;
    if (!current.deviceAuthenticationSupported) return false;
    final authenticated = await _repository.authenticate();
    if (!authenticated) return false;
    await _repository.setEnabled(true);
    ref.read(appUnlockedProvider.notifier).unlock();
    state = AsyncData(current.copyWith(appLockEnabled: true));
    await _notifySecurityChange(
      title: 'Pocket Planner app lock enabled',
      body: 'Device authentication is now required to access your financial information.',
    );
    return true;
  }

  Future<void> disableAppLock() async {
    final authenticated = await _repository.authenticate();
    if (!authenticated) throw StateError('Authentication was cancelled.');
    await _repository.setEnabled(false);
    ref.read(appUnlockedProvider.notifier).unlock();
    state = AsyncData(state.requireValue.copyWith(appLockEnabled: false));
    await _notifySecurityChange(
      title: 'Pocket Planner app lock disabled',
      body: 'Device authentication is no longer required when opening the app.',
    );
  }

  Future<bool> authenticate() async {
    final authenticated = await _repository.authenticate();
    if (authenticated) ref.read(appUnlockedProvider.notifier).unlock();
    return authenticated;
  }

  Future<void> setLockDelay(int seconds) async {
    if (!const [0, 30, 60, 300].contains(seconds)) {
      throw ArgumentError.value(seconds, 'seconds');
    }
    await _repository.setLockDelay(seconds);
    state = AsyncData(state.requireValue.copyWith(lockDelaySeconds: seconds));
  }

  Future<void> _notifySecurityChange({
    required String title,
    required String body,
  }) async {
    final preferences = ref.read(notificationPreferencesProvider);
    if (!preferences.enabled || !preferences.systemAlerts) return;
    try {
      await NotificationService.instance.show(
        id: stableNotificationId(
          '$title:${DateTime.now().millisecondsSinceEpoch}',
        ),
        title: title,
        body: body,
        payload: 'system:security',
      );
    } on Object {
      // Notification delivery must not roll back a security preference.
    }
  }
}
