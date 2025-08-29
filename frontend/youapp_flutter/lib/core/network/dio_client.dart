
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../env.dart';

class DioClient {
  DioClient._();
  static final Dio _dio = Dio(BaseOptions(baseUrl: Env.baseUrl));
  static const _storage = FlutterSecureStorage();

  static Dio get instance {
    _dio.interceptors.clear();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, h) async {
        final token = await _storage.read(key: 'token');
        if (token != null) o.headers['Authorization'] = 'Bearer $token';
        h.next(o);
      },
    ));
    return _dio;
  }

  static Future<void> saveToken(String t) async =>
      _storage.write(key: 'token', value: t);

  static Future<void> clearToken() async =>
      _storage.delete(key: 'token');
}
