import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class DioLoggingInterceptor {
  /// Prevents nested registration/session values from reaching diagnostics.
  static Object? redact(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString(): _isSensitive(entry.key.toString())
              ? '[redacted]'
              : redact(entry.value),
      };
    }
    if (value is Iterable) return value.map(redact).toList();
    return value;
  }

  /// Formats a headers, query, or body value as indented, redacted JSON.
  static String toPrettyJson(Object? value) {
    final encoder = JsonEncoder.withIndent('  ', (object) => object.toString());
    return encoder.convert(redact(_toJsonValue(value)));
  }

  static Object? _toJsonValue(Object? value) {
    if (value is FormData) {
      return {
        'fields': Map.fromEntries(value.fields),
        'files': {
          for (final file in value.files) file.key: file.value.filename,
        },
      };
    }
    if (value is String) return _decodeIfJson(value);
    return value;
  }

  static Object? _decodeIfJson(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }

  static String _formatPayload(RequestOptions request, Object? payload) {
    final isSensitive = request.extra['sensitivePayload'] == true;
    return toPrettyJson(isSensitive ? '[redacted]' : payload);
  }

  static bool _isSensitive(String key) {
    final normalized = key.toLowerCase().replaceAll(RegExp(r'[-_]'), '');
    return normalized.contains('token') ||
        normalized.contains('credential') ||
        normalized == 'authorization' ||
        normalized == 'apikey' ||
        normalized == 'password';
  }

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0, // Number of stack trace lines to display
      errorMethodCount: 5, // Number of stack trace lines for errors
      lineLength: 80, // Width of the log line
      colors: true, // Enable colored logs
      printEmojis: true, // Add emojis to log levels
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static InterceptorsWrapper getInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        _logger.i('==: Method => ${options.method}');
        _logger.d('==: Headers => ${toPrettyJson(options.headers)}');
        _logger.i(
          '==: Request => ${options.uri.replace(query: '', fragment: '')}',
        );
        _logger.d(
          '==: Request Body => ${_formatPayload(options, options.data)}',
        );
        _logger.d(
          '==: Request Query => ${toPrettyJson(options.queryParameters)}',
        );
        return handler.next(options);
      },
      onResponse: (response, handler) {
        _logger.i(
          '==: {${response.realUri.path}} Response => '
          '${_formatPayload(response.requestOptions, response.data)}',
        );
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        // Exceptions may embed raw request data; log only safe metadata.
        _logger.e(
          'Request failed: ${e.type.name}, '
          'status: ${e.response?.statusCode}',
        );
        // The response body is the server's own error payload (e.g. an Edge
        // Function's {"error": ...}) — redact it in case it echoes fields.
        if (e.response?.data != null) {
          _logger.e(
            '==: Error Response => '
            '${_formatPayload(e.requestOptions, e.response?.data)}',
          );
        }
        return handler.next(e);
      },
    );
  }
}
