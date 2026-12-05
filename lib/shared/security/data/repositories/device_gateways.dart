import '../../../../handlers/biometric_handler.dart';
import '../../../../handlers/privacy_screen_handler.dart';
import '../../domain/repositories/biometric_gateway.dart';
import '../../domain/repositories/preview_privacy.dart';

final class DeviceBiometricGateway implements BiometricGateway {
  const DeviceBiometricGateway(this._biometrics);

  final BiometricHandler _biometrics;

  @override
  Future<bool> isAvailable() => _biometrics.isAvailable();

  @override
  Future<bool> authenticate(String reason) => _biometrics.authenticate(reason);
}

final class DevicePreviewPrivacy implements PreviewPrivacy {
  const DevicePreviewPrivacy(this._screen);

  final PrivacyScreenHandler _screen;

  @override
  Future<void> setHidden(bool isHidden) => _screen.setPreviewHidden(isHidden);
}
