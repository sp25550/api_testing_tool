import 'package:dio/dio.dart';
import 'dart:convert';

class ApiResponse {
  final int statusCode;
  final dynamic data;
  final int responseTime;
  final String error;

  ApiResponse({
    required this.statusCode,
    required this.data,
    required this.responseTime,
    this.error = '',
  });
}

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<ApiResponse> sendRequest({
    required String method,
    required String url,
    required Map<String, String> headers,
    required String body,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      dynamic parsedBody;

      if (body.isNotEmpty) {
        try {
          parsedBody = json.decode(body);
        } catch (_) {
          parsedBody = body;
        }
      }

      final options = Options(
        method: method,
        headers: headers,
      );

      final response = await _dio.request(
        url,
        data: parsedBody,
        options: options,
      );

      stopwatch.stop();

      return ApiResponse(
        statusCode: response.statusCode ?? 0,
        data: response.data,
        responseTime: stopwatch.elapsedMilliseconds,
      );
    } on DioException catch (e) {
      stopwatch.stop();

      return ApiResponse(
        statusCode: e.response?.statusCode ?? 0,
        data: e.response?.data ?? {},
        responseTime: stopwatch.elapsedMilliseconds,
        error: e.message ?? 'Request failed',
      );
    } catch (e) {
      stopwatch.stop();

      return ApiResponse(
        statusCode: 0,
        data: {},
        responseTime: stopwatch.elapsedMilliseconds,
        error: e.toString(),
      );
    }
  }
}