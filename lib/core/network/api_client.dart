import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio) {
    _dio.options.connectTimeout = const Duration(milliseconds: AppConstants.connectTimeout);
    _dio.options.receiveTimeout = const Duration(milliseconds: AppConstants.receiveTimeout);
    
    // Add logger interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        developer.log('API Request: [${options.method}] ${options.uri}');
        developer.log('Headers: ${options.headers}');
        developer.log('Data: ${options.data}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        developer.log('API Response: [${response.statusCode}] ${response.requestOptions.uri}');
        developer.log('Data: ${response.data}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        developer.log('API Error: [${e.response?.statusCode}] ${e.requestOptions.uri}');
        developer.log('Message: ${e.message}');
        developer.log('Error Data: ${e.response?.data}');
        return handler.next(e);
      },
    ));
  }

  /// Sends a POST request to create a payment intent.
  Future<Response> post(String path, {Object? data, Options? options}) async {
    try {
      return await _dio.post(path, data: data, options: options);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Sends a GET request.
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters, Options? options}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters, options: options);
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  Exception _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return DioException(
          requestOptions: e.requestOptions,
          error: 'The connection timed out. Please check your internet connection.',
          type: e.type,
        );
      case DioExceptionType.badResponse:
        final errorMessage = e.response?.data?['error'] ?? 'Server returned an error';
        return Exception(errorMessage);
      case DioExceptionType.cancel:
        return Exception('The request was cancelled.');
      default:
        return Exception('A network error occurred. Please try again.');
    }
  }
}
