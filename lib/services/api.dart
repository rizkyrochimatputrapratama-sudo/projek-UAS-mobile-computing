import 'dart:convert';
import 'package:dio/dio.dart';
import 'session.dart';

class Api {
  static const String baseUrl = "https://rizky.tif-lbj.my.id/api-rizky";

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    ),
  );

  static Map<String, dynamic> _ensureMap(dynamic data) {
    if (data is String) {
      final decoded = jsonDecode(data);
      return Map<String, dynamic>.from(decoded);
    }
    if (data is Map) return Map<String, dynamic>.from(data);
    throw Exception("Response API bukan JSON Map: $data");
  }

  static Future<Map<String, dynamic>> getJson(
      String path, {
        Map<String, dynamic>? query,
      }) async {
    final res = await dio.get(path, queryParameters: query);
    return _ensureMap(res.data);
  }

  static Future<Map<String, dynamic>> postForm(
      String path,
      Map<String, dynamic> data,
      ) async {
    final res = await dio.post(path, data: FormData.fromMap(data));
    return _ensureMap(res.data);
  }

  // ✅ AUTH helpers (untuk favorites & endpoint yang butuh token)
  static Future<Options> _authOptions() async {
    final token = await Session.token();
    return Options(headers: {
      if (token != null) "Authorization": "Bearer $token",
    });
  }

  static Future<Map<String, dynamic>> getAuthJson(
      String path, {
        Map<String, dynamic>? query,
      }) async {
    final opt = await _authOptions();
    final res = await dio.get(path, queryParameters: query, options: opt);
    return _ensureMap(res.data);
  }

  static Future<Map<String, dynamic>> postAuthForm(
      String path,
      Map<String, dynamic> data,
      ) async {
    final opt = await _authOptions();
    final res = await dio.post(path, data: FormData.fromMap(data), options: opt);
    return _ensureMap(res.data);
  }
}
