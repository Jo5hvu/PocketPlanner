import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_planner/core/services/local_storage_provider.dart';

class ProfileSettings {
  const ProfileSettings({
    this.currency = 'Malaysian Ringgit (RM)',
    this.monthlyIncome = 0,
    this.openingBalance = 0,
    this.notificationsEnabled = true,
  });
  final String currency;
  final double monthlyIncome;
  final double openingBalance;
  final bool notificationsEnabled;
  ProfileSettings copyWith({
    String? currency,
    double? monthlyIncome,
    double? openingBalance,
    bool? notificationsEnabled,
  }) => ProfileSettings(
    currency: currency ?? this.currency,
    monthlyIncome: monthlyIncome ?? this.monthlyIncome,
    openingBalance: openingBalance ?? this.openingBalance,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );
}

final profileSettingsProvider =
    NotifierProvider<ProfileSettingsNotifier, ProfileSettings>(
      ProfileSettingsNotifier.new,
    );

class ProfileSettingsNotifier extends Notifier<ProfileSettings> {
  static const _incomeKey = 'profile_monthly_income';
  static const _balanceKey = 'profile_opening_balance';
  static const _notificationsKey = 'profile_notifications';

  @override
  ProfileSettings build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    return ProfileSettings(
      monthlyIncome: preferences.getDouble(_incomeKey) ?? 0,
      openingBalance: preferences.getDouble(_balanceKey) ?? 0,
      notificationsEnabled: preferences.getBool(_notificationsKey) ?? true,
    );
  }

  Future<void> setMonthlyIncome(double value) async {
    state = state.copyWith(monthlyIncome: value);
    await ref.read(sharedPreferencesProvider).setDouble(_incomeKey, value);
  }

  Future<void> setOpeningBalance(double value) async {
    state = state.copyWith(openingBalance: value);
    await ref.read(sharedPreferencesProvider).setDouble(_balanceKey, value);
  }

  Future<void> toggleNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await ref
        .read(sharedPreferencesProvider)
        .setBool(_notificationsKey, enabled);
  }
}
