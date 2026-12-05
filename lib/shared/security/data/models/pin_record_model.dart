import 'dart:convert';

import '../../domain/entities/pin_record.dart';

/// Stored form of [PinRecord].
abstract final class PinRecordModel {
  static String encode(PinRecord record) => jsonEncode({
    'salt': base64Encode(record.salt),
    'hash': base64Encode(record.hash),
    'iterations': record.iterations,
  });

  static PinRecord decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return PinRecord(
      salt: base64Decode(json['salt'] as String),
      hash: base64Decode(json['hash'] as String),
      iterations: json['iterations'] as int,
    );
  }
}
