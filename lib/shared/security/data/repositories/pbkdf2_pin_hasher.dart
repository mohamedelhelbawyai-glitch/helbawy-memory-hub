import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../domain/entities/pin_record.dart';
import '../../domain/repositories/pin_hasher.dart';

/// PBKDF2-HMAC-SHA256 with a random salt, computed off the UI isolate.
final class Pbkdf2PinHasher implements PinHasher {
  const Pbkdf2PinHasher({this.iterations = defaultIterations});

  static const defaultIterations = 100000;
  static const _saltLength = 16;
  static const _hashBits = 256;

  final int iterations;

  @override
  Future<PinRecord> create(String pin) async {
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    return PinRecord(
      salt: salt,
      hash: await _derive(pin, salt, iterations),
      iterations: iterations,
    );
  }

  @override
  Future<bool> matches(String pin, PinRecord record) async {
    final hash = await _derive(pin, record.salt, record.iterations);
    return _isSame(hash, record.hash);
  }

  static Future<List<int>> _derive(String pin, List<int> salt, int iterations) {
    return Isolate.run(() async {
      final algorithm = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: _hashBits,
      );
      final key = await algorithm.deriveKeyFromPassword(
        password: pin,
        nonce: salt,
      );
      return key.extractBytes();
    });
  }

  /// Compares in constant time.
  static bool _isSame(List<int> first, List<int> second) {
    if (first.length != second.length) return false;
    var difference = 0;
    for (var index = 0; index < first.length; index++) {
      difference |= first[index] ^ second[index];
    }
    return difference == 0;
  }
}
