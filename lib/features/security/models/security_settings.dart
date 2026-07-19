class SecuritySettings {
  const SecuritySettings({
    required this.appLockEnabled,
    required this.lockDelaySeconds,
    required this.deviceAuthenticationSupported,
    required this.biometricsEnrolled,
  });

  final bool appLockEnabled;
  final int lockDelaySeconds;
  final bool deviceAuthenticationSupported;
  final bool biometricsEnrolled;

  SecuritySettings copyWith({
    bool? appLockEnabled,
    int? lockDelaySeconds,
    bool? deviceAuthenticationSupported,
    bool? biometricsEnrolled,
  }) => SecuritySettings(
    appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    lockDelaySeconds: lockDelaySeconds ?? this.lockDelaySeconds,
    deviceAuthenticationSupported:
        deviceAuthenticationSupported ?? this.deviceAuthenticationSupported,
    biometricsEnrolled: biometricsEnrolled ?? this.biometricsEnrolled,
  );
}
