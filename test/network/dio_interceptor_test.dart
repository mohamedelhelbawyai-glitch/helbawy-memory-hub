import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/network/dio_interceptor.dart';

void main() {
  Object? logged(Object? value) =>
      jsonDecode(DioLoggingInterceptor.toPrettyJson(value));

  test('formats a body as indented JSON', () {
    expect(DioLoggingInterceptor.toPrettyJson({'id': 1}), '{\n  "id": 1\n}');
  });

  test('redacts secrets inside a JSON string body', () {
    expect(logged('{"user":{"access_token":"abc"}}'), {
      'user': {'access_token': '[redacted]'},
    });
  });

  test('redacts secrets inside form data', () {
    final form = FormData.fromMap({'name': 'a', 'password': 'b'});

    expect(logged(form), {
      'fields': {'name': 'a', 'password': '[redacted]'},
      'files': <String, Object?>{},
    });
  });

  test('keeps a plain text body readable', () {
    expect(logged('not json'), 'not json');
  });
}
