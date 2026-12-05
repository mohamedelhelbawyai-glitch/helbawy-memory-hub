/// Route paths for the app. Use these constants instead of raw strings.
abstract final class AppRoutes {
  static const home = '/';
  static const settings = '/settings';
  static const welcome = '/welcome';
  static const lock = '/lock';
  static const pinSetup = '/pin/setup';
  static const pinVerify = '/pin/verify';
  static const loading = '/loading';
  static const storageError = '/storage-error';

  static const _purpose = 'purpose';

  static String pinVerifyFor(PinPurpose purpose) =>
      '$pinVerify?$_purpose=${purpose.name}';

  static PinPurpose pinPurposeOf(Map<String, String> query) =>
      PinPurpose.values.asNameMap()[query[_purpose]] ?? PinPurpose.turnOff;
}

/// Why the owner is asked for the current PIN.
enum PinPurpose { turnOff, change }
