import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/profile.dart';
import '../storage/auth_store.dart';

class ProfileApi {
  ProfileApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  final String base =
      const String.fromEnvironment('YOUAPP_API', defaultValue: 'http://10.0.2.2:3000');

  Uri _u(String path, [Map<String, String>? q]) =>
      Uri.parse('$base$path').replace(queryParameters: q);

  Future<Map<String, String>> _headers() async {
    final token = await AuthStore.instance.token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Profile> getProfile() async {
    final res = await _client
        .get(_u('/api/profile'), headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('GET /api/profile -> ${res.statusCode} ${res.body}');
    }
    final decoded = jsonDecode(res.body);
    final map = (decoded is Map && decoded['data'] is Map)
        ? decoded['data'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Profile.fromJson(map);
  }

  Future<Profile> updateProfile(Profile p) async {
    final payload = jsonEncode(p.toJson());
    final res = await _client
        .put(_u('/api/profile'), headers: await _headers(), body: payload)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('PUT /api/profile -> ${res.statusCode} ${res.body}');
    }
    final decoded = jsonDecode(res.body);
    final map = (decoded is Map && decoded['data'] is Map)
        ? decoded['data'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Profile.fromJson(map);
  }

  Future<List<Profile>> listProfiles({int page = 1, int limit = 20, String? search}) async {
    final q = <String, String>{
      'page': '$page',
      'limit': '$limit',
      if (search != null && search.isNotEmpty) 'q': search,
    };

    final res = await _client
        .get(_u('/api/profiles', q), headers: await _headers())
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('GET /api/profiles -> ${res.statusCode} ${res.body}');
    }

    final decoded = jsonDecode(res.body);
    final list = (decoded is Map && decoded['data'] is List)
        ? decoded['data'] as List
        : decoded as List;
    return list
        .map((e) => Profile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  void close() => _client.close();
}
