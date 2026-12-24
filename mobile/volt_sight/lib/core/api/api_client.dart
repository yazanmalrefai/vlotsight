import 'package:dio/dio.dart';

import '../storage.dart';
import 'api_error.dart';

/// Thin wrapper around Dio: adds the token, turns failures into [ApiError],
/// and reports a 401 (outside login) through [onUnauthorized].
class ApiClient {
  ApiClient({required String baseUrl, required this.storage})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          contentType: 'application/json',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        )) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await storage.readToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    }));
  }

  final Dio _dio;
  final AppStorage storage;

  /// Set by AuthCubit: called when the token is rejected.
  void Function()? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: _clean(query)));

  Future<dynamic> post(String path, {Object? body}) => _send(() => _dio.post(path, data: body));

  Future<dynamic> put(String path, {Object? body}) => _send(() => _dio.put(path, data: body));

  Future<dynamic> delete(String path, {Object? body}) => _send(() => _dio.delete(path, data: body));

  /// Drops null values so optional query parameters are simply left out.
  Map<String, dynamic>? _clean(Map<String, dynamic>? q) =>
      q == null ? null : (Map.of(q)..removeWhere((_, v) => v == null));

  Future<dynamic> _send(Future<Response> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      final r = e.response;
      if (r == null) throw ApiError(0, e.message ?? '');
      final error = ApiError.fromResponse(r.statusCode ?? 0, r.data);
      final path = e.requestOptions.path;
      final isAuthCall = path.startsWith('/api/auth/') && !path.endsWith('/logout');
      if (error.status == 401 && !isAuthCall) onUnauthorized?.call();
      throw error;
    }
  }
}
