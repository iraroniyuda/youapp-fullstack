import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/profile.dart';
import '../storage/auth_store.dart';

class HomeApi {
  final String base =
      const String.fromEnvironment('YOUAPP_API', defaultValue: 'http://localhost:3000');

  static const String feedPath = '/api/users';

  Future<Map<String, String>> _headers() async {
    final token = await AuthStore.instance.token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<Profile>> fetchFeed({int page = 1, int limit = 20}) async {
    final uri = Uri.parse('$base$feedPath?page=$page&limit=$limit');
    final res = await http.get(uri, headers: await _headers());
    if (res.statusCode != 200) {
      throw 'GET $feedPath -> ${res.statusCode} ${res.body}';
    }

    final body = jsonDecode(res.body);
    final List list = (body is List) ? body : (body['data'] ?? []);

    return list.map<Profile>((raw) {
      final m = raw as Map<String, dynamic>;
      final normalized = <String, dynamic>{
        'id': m['id'] ?? m['_id'],
        'username': m['username'],
        'displayName': m['displayName'],
        'avatarUrl': m['avatarUrl'],
        'horoscope': m['horoscope'],
        'zodiac': m['zodiac'],
        'birthday': m['birthday'],
      };
      return Profile.fromJson(normalized);
    }).toList();
  }
}
