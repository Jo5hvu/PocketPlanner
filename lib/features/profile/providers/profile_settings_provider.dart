import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileSettings {
  const ProfileSettings({
    this.currency = 'Malaysian Ringgit (RM)',
  });
  final String currency;
  ProfileSettings copyWith({
    String? currency,
  }) => ProfileSettings(
    currency: currency ?? this.currency,
  );
}

final profileSettingsProvider =
    NotifierProvider<ProfileSettingsNotifier, ProfileSettings>(
      ProfileSettingsNotifier.new,
    );

class ProfileSettingsNotifier extends Notifier<ProfileSettings> {
  @override
  ProfileSettings build() => const ProfileSettings();
}
