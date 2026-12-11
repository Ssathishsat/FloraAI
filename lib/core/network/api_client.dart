import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../errors/failures.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: AppConstants.connectTimeout,
    receiveTimeout: AppConstants.receiveTimeout,
    headers: {'Accept': 'application/json'},
  ));
  dio.interceptors.addAll([_AuthInterceptor(), LogInterceptor(requestBody: false, responseBody: false)]);
  return dio;
});

class _AuthInterceptor extends Interceptor {
  static const _storage = FlutterSecureStorage();
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }
}

Failure dioErrorToFailure(DioException e) {
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError) {
    return const NetworkFailure();
  }
  final status = e.response?.statusCode;
  final msg = _extractMessage(e.response?.data);
  return switch (status) {
    400 => ValidationFailure(message: msg ?? 'Invalid request.'),
    401 => AuthFailure(message: msg ?? 'Unauthorized. Please log in again.'),
    403 => AuthFailure(message: msg ?? 'Access denied.', code: '403'),
    404 => NotFoundFailure(message: msg ?? 'Resource not found.'),
    422 => ValidationFailure(message: msg ?? 'Validation error.'),
    429 => const ServerFailure(message: 'Too many requests. Please wait a moment.', code: '429'),
    _ => ServerFailure(message: msg ?? 'Server error. Please try again.'),
  };
}

String? _extractMessage(dynamic data) {
  if (data == null) return null;
  if (data is Map) return (data['detail'] ?? data['message'] ?? data['error'])?.toString();
  return data.toString();
}
