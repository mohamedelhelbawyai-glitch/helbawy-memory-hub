import 'package:local_auth/local_auth.dart';

/// Fingerprint and face unlock. Never throws: a failure is simply "no".
class BiometricHandler {
  BiometricHandler([LocalAuthentication? authentication])
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  /// Whether the device has at least one enrolled biometric.
  Future<bool> isAvailable() async {
    try {
      return (await _authentication.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate(String reason) async {
    try {
      return await _authentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } catch (_) {
      return false;
    }
  }
}
