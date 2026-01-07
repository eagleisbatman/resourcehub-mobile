import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/auth_storage.dart';

class ApiClient {
  final Dio _dio;
  final AuthStorage _authStorage;

  ApiClient(this._dio, this._authStorage) {
    _dio.options.baseUrl = 'https://api.example.com';
    _dio.options.headers['Content-Type'] = 'application/json';
    
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _authStorage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshToken = await _authStorage.getRefreshToken();
            if (refreshToken != null) {
              try {
                final response = await _dio.post('/api/auth/refresh', data: {
                  'refreshToken': refreshToken,
                });
                final newAccessToken = response.data['data']['accessToken'];
                await _authStorage.saveTokens(
                  newAccessToken,
                  response.data['data']['refreshToken'] ?? refreshToken,
                );
                error.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
                return handler.resolve(await _dio.fetch(error.requestOptions));
              } catch (e) {
                await _authStorage.clearTokens();
              }
          }
          return handler.next(error);
        },
      }),
    );
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> patch(String path, {dynamic data}) {
    return _dio.patch(path, data: data);
  }

  Future<Response> delete(String path) {
    return _dio.delete(path);
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = Dio();
  final authStorage = ref.watch(authStorageProvider);
  return ApiClient(dio, authStorage);
});

