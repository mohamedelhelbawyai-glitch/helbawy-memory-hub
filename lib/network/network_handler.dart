import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../configurations/app_environment.dart';
import 'dio_interceptor.dart';
import 'request_instructions.dart';

class DioClient {
  Dio dio = Dio();
  static DioClient instance = DioClient._internal();

  DioClient._internal() {
    dio.options.baseUrl = AppEnvironment.current.apiBaseUrl;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final timeout = options.extra['connectTimeout'];
          if (timeout is Duration) options.connectTimeout = timeout;
          handler.next(options);
        },
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(DioLoggingInterceptor.getInterceptor());
    }
    dio.options.headers = {"Accept": "application/json"};
  }

  Future<Response> request(
    RequestInstructions instructions, {
    Function(Object error)? onError,
  }) async {
    try {
      return await dio.request(
        instructions.url,
        queryParameters: instructions.queryParameters,
        data: instructions.body,
        options: instructions.options,
        cancelToken: instructions.cancelToken,
        onReceiveProgress: instructions.onReceiveProgress,
      );
    } catch (e) {
      onError?.call(e);
      rethrow;
    }
  }

  // Future<Response> get(
  //   String url, {
  //   Map<String, dynamic>? queryParameters,
  //   Options? options,
  //   CancelToken? cancelToken,
  //   ProgressCallback? onReceiveProgress,
  //   Object? data,
  // }) async {
  //   try {
  //     return await dio.get(
  //       url,
  //       queryParameters: queryParameters,
  //       options: options,
  //       cancelToken: cancelToken,
  //       onReceiveProgress: onReceiveProgress,
  //       data: data,
  //     );
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  // Future<Response> post(
  //   String url, {
  //   Map<String, dynamic>? queryParameters,
  //   Object? body,
  //   Options? options,
  //   CancelToken? cancelToken,
  //   ProgressCallback? onReceiveProgress,
  // }) async {
  //   try {
  //     return await dio.post(
  //       url,
  //       queryParameters: queryParameters,
  //       data: body,
  //       options: options,
  //       cancelToken: cancelToken,
  //       onReceiveProgress: onReceiveProgress,
  //     );
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
}
