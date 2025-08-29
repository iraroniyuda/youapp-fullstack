// data/repositories/auth_repository.dart
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthRepository {
  final String base =
      const String.fromEnvironment('YOUAPP_API', defaultValue: 'http://localhost:3000');

  Future<String> register({
    required String email,
    required String password,
    required String username,
  }) async {
    final res = await http.post(
      Uri.parse('$base/api/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'username': username}),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['token'] as String;
    }

    throw _extractError(res.statusCode, res.body);
  }

  Future<String> login({required String email, required String password}) async {
    final res = await http.post(
      Uri.parse('$base/api/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['token'] as String;
    }

    throw _extractError(res.statusCode, res.body);
  }

  String _extractError(int code, String body) {
    try {
      final m = jsonDecode(body) as Map<String, dynamic>;
      if (m['message'] != null) return m['message'].toString();
      if (m['error'] != null) return m['error'].toString();
    } catch (_) {}
    return 'HTTP $code: $body';
  }
}
