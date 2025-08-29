import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthApi {
  final String base =
      const String.fromEnvironment('YOUAPP_API', defaultValue: 'http://localhost:3000');

  Map<String, String> get _jsonHeaders => {'Content-Type': 'application/json'};

  Map<String, dynamic> _jsonOrEmpty(String body) {
    try {
      final v = jsonDecode(body);
      return v is Map<String, dynamic> ? v : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _err(http.Response r) {
    final j = _jsonOrEmpty(r.body);
    return (j['message'] ?? j['error'] ?? 'HTTP ${r.statusCode}').toString();
  }

  Future<String> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$base/api/login'),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final j = _jsonOrEmpty(res.body);
      final token = (j['token'] ?? j['access_token'] ?? (j['data']?['token'])).toString();
      if (token.isNotEmpty && token != 'null') return token;
      throw 'Login success but no token returned';
    }
    throw _err(res);
  }

  Future<String?> register(String email, String username, String password) async {
    final res = await http.post(
      Uri.parse('$base/api/register'),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email, 'username': username, 'password': password}),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final j = _jsonOrEmpty(res.body);
      final token = (j['token'] ?? j['access_token'] ?? (j['data']?['token']));
      return token is String && token.isNotEmpty ? token : null;
    }
    throw _err(res);
  }
}
