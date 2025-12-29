// lib/utils/api_client.dart
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => statusCode == null ? message : 'HTTP $statusCode: $message';
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const _tokenKey = 'auth_token';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> setToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, token);
    }
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
        : ApiConfig.baseUrl;
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$p').replace(queryParameters: query);
  }

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        h['Authorization'] = 'Bearer $token';
      }
    }
    return h;
  }

  Future<dynamic> get(String path, {bool auth = false, Map<String, String>? query}) async {
    return _request('GET', path, auth: auth, query: query);
  }

  Future<dynamic> post(String path, {bool auth = false, Object? body}) async {
    return _request('POST', path, auth: auth, body: body);
  }

  Future<dynamic> patch(String path, {bool auth = false, Object? body}) async {
    return _request('PATCH', path, auth: auth, body: body);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    bool auth = false,
    Object? body,
    Map<String, String>? query,
  }) async {
    final client = HttpClient();
    try {
      final uri = _uri(path, query);
      final req = await client.openUrl(method, uri);

      final headers = await _headers(auth: auth);
      headers.forEach((k, v) => req.headers.set(k, v));

      if (body != null) {
        req.add(utf8.encode(jsonEncode(body)));
      }

      final res = await req.close();
      final resBody = await res.transform(utf8.decoder).join();
      dynamic json;
      if (resBody.isNotEmpty) {
        try {
          json = jsonDecode(resBody);
        } catch (_) {
          json = resBody;
        }
      }

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return json;
      }

      // coba ambil pesan error dari backend {message, error}
      String message = 'Request gagal';
      if (json is Map) {
        if (json['message'] != null) message = json['message'].toString();
        if (json['error'] != null) message = '${message}: ${json['error']}';
      } else if (json is String && json.isNotEmpty) {
        message = json;
      }

      throw ApiException(message, statusCode: res.statusCode);
    } on SocketException catch (e) {
      throw ApiException('Tidak bisa konek ke server: ${e.message}');
    } finally {
      client.close(force: true);
    }
  }
}
