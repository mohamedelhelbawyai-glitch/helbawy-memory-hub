import 'dart:convert';

import '../../domain/entities/attempt_state.dart';

/// Stored form of [AttemptState].
abstract final class AttemptStateModel {
  static String encode(AttemptState attempts) => jsonEncode({
    'failedCount': attempts.failedCount,
    'waitUntil': attempts.waitUntil?.millisecondsSinceEpoch,
    'waitSeconds': attempts.waitLength?.inSeconds,
  });

  static AttemptState decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final waitUntil = json['waitUntil'] as int?;
    final waitSeconds = json['waitSeconds'] as int?;
    return AttemptState(
      failedCount: json['failedCount'] as int,
      waitUntil: waitUntil == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(waitUntil),
      waitLength: waitSeconds == null ? null : Duration(seconds: waitSeconds),
    );
  }
}
