import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pocket_planner/features/security/models/security_settings.dart';

class SecurityRepository {
  SecurityRepository({
    FlutterSecureStorage? storage,
    LocalAuthentication? authentication,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _authentication = authentication ?? LocalAuthentication();

  static const _enabledKey = 'security_app_lock_enabled';
  static const _delayKey = 'security_lock_delay_seconds';
  final FlutterSecureStorage _storage;
  final LocalAuthentication _authentication;

  Future<SecuritySettings> load() async {
    var supported = false;
    var enrolled = false;
    try {
      supported = await _authentication.isDeviceSupported();
      enrolled = (await _authentication.getAvailableBiometrics()).isNotEmpty;
    } on Object {
      // Unsupported platforms and test environments keep local auth disabled.
    }

    String? enabled;
    String? delay;
    try {
      enabled = await _storage.read(key: _enabledKey);
      delay = await _storage.read(key: _delayKey);
    } on Object {
      // Secure storage may be unavailable on an unsupported platform.
    }
    return SecuritySettings(
      appLockEnabled: enabled == 'true' && supported,
      lockDelaySeconds: int.tryParse(delay ?? '') ?? 0,
      deviceAuthenticationSupported: supported,
      biometricsEnrolled: enrolled,
    );
  }

  Future<bool> authenticate() async {
    try {
      return await _authentication.authenticate(
        localizedReason: 'Unlock Pocket Planner to access your financial information',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on Object {
      return false;
    }
  }

  Future<void> setEnabled(bool enabled) =>
      _storage.write(key: _enabledKey, value: enabled.toString());

  Future<void> setLockDelay(int seconds) =>
      _storage.write(key: _delayKey, value: seconds.toString());
}
