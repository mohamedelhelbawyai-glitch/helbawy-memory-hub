import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_hub/shared/security/data/models/pin_record_model.dart';
import 'package:my_hub/shared/security/data/repositories/lock_repository_impl.dart';
import 'package:my_hub/shared/security/domain/entities/pin_record.dart';
import 'package:my_hub/shared/security/domain/repositories/biometric_gateway.dart';
import 'package:my_hub/shared/security/domain/repositories/install_marker.dart';
import 'package:my_hub/shared/security/domain/repositories/pin_hasher.dart';
import 'package:my_hub/shared/security/domain/repositories/preview_privacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeBiometrics implements BiometricGateway {
  bool available = true;
  bool succeeds = false;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return succeeds;
  }
}

class FakePrivacy implements PreviewPrivacy {
  bool isHidden = false;

  @override
  Future<void> setHidden(bool value) async => isHidden = value;
}

/// The file that backups never carry, kept in memory.
class FakeInstallMarker implements InstallMarker {
  FakeInstallMarker({this.isPresent = false});

  bool isPresent;
  bool isBroken = false;
  int creations = 0;

  @override
  Future<bool> exists() async {
    if (isBroken) throw Exception('marker');
    return isPresent;
  }

  @override
  Future<void> create() async {
    if (isBroken) throw Exception('marker');
    creations++;
    isPresent = true;
  }
}

/// Keeps the PIN readable so tests stay fast.
class FakePinHasher implements PinHasher {
  /// Set it to keep the hasher busy until completed.
  Completer<void>? hold;

  @override
  Future<PinRecord> create(String pin) async {
    await hold?.future;
    return record(pin);
  }

  @override
  Future<bool> matches(String pin, PinRecord stored) async {
    await hold?.future;
    return String.fromCharCodes(stored.hash) == pin;
  }

  static PinRecord record(String pin) =>
      PinRecord(salt: const [1], hash: pin.codeUnits, iterations: 1);
}

class TestClock {
  DateTime now = DateTime(2026, 12, 5, 12);

  DateTime call() => now;

  void advance(Duration duration) => now = now.add(duration);
}

/// Fresh storage, as on a device that has never run the app.
void emptyStorage() => seedStorage();

/// Storage of an owner who finished the welcome.
void seedStorage({
  Map<String, Object> preferences = const {},
  Map<String, String> secure = const {},
}) {
  SharedPreferences.setMockInitialValues(Map.of(preferences));
  FlutterSecureStorage.setMockInitialValues(Map.of(secure));
}

void seedFinishedOwner({
  String? pin,
  bool biometric = false,
  int lockAfterMinutes = 1,
}) {
  seedStorage(
    preferences: {
      LockPreferenceKeys.installed: true,
      'welcomeFinished': true,
      LockPreferenceKeys.lockEnabled: pin != null,
      LockPreferenceKeys.lockAfterMinutes: lockAfterMinutes,
    },
    secure: {
      if (pin != null)
        SecureKeys.pinRecord: PinRecordModel.encode(FakePinHasher.record(pin)),
      if (biometric) SecureKeys.biometricEnabled: 'true',
    },
  );
}
