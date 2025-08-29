// lib/data/services/chat_api.dart
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/conversation.dart';
import '../models/message.dart';
import '../storage/auth_store.dart';

class ChatApi {
  final Uri _base;
  Uri get base => _base;
  ChatApi({String? base})
      : _base = Uri.parse(
          base ??
              const String.fromEnvironment(
                'YOUAPP_API',
                defaultValue: 'http://localhost:3000',
              ),
        );


  Future<Map<String, String>> _headers() async {
    final token = await AuthStore.instance.token;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final clean = path.startsWith('/') ? path.substring(1) : path;
    final u = _base.resolve(clean);
    return (query == null || query.isEmpty) ? u : u.replace(queryParameters: query);
  }

  Future<http.Response> _get(String path, {Map<String, String>? query}) async {
    return http
        .get(_uri(path, query), headers: await _headers())
        .timeout(const Duration(seconds: 20));
  }

  Future<http.Response> _post(String path, {Object? body}) async {
    return http
        .post(_uri(path), headers: await _headers(), body: body)
        .timeout(const Duration(seconds: 20));
  }

  T _decode<T>(http.Response res, {T Function(dynamic json)? map}) {
    dynamic parsed;
    try {
      parsed = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (e) {
      throw 'HTTP ${res.statusCode}: gagal parse JSON -> ${res.body}';
    }
    if (map != null) return map(parsed);
    return parsed as T;
  }

  int _toInt(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
    }

  Future<List<Conversation>> getConversations() async {
    final res = await _get('/api/conversations');
    if (res.statusCode != 200) {
      throw 'GET /api/conversations -> ${res.statusCode} ${res.body}';
    }
    final list = _decode(res, map: (j) => (j is List) ? j : (j['data'] ?? [])) as List;
    return list.map((e) => Conversation.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<({
    List<Message> data,
    int page,
    int limit,
    int total,
    String conversationId,
  })> viewMessages({
    String? peerId,
    String? conversationId,
    int page = 1,
    int limit = 30,
  }) async {
    final q = <String, String>{
      if (peerId != null) 'peerId': peerId,
      if (conversationId != null) 'conversationId': conversationId,
      'page': '$page',
      'limit': '$limit',
    };

    final res = await _get('/api/viewMessages', query: q);
    if (res.statusCode != 200) {
      throw 'GET /api/viewMessages -> ${res.statusCode} ${res.body}';
    }

    final obj = _decode<Map<String, dynamic>>(res);
    final list = ((obj['data'] as List?) ?? const [])
        .map((e) => Message.fromJson(e as Map<String, dynamic>))
        .toList();

    final p = _toInt(obj['page'], page);
    final l = _toInt(obj['limit'], limit);
    final t = _toInt(obj['total'], list.length);
    final cid = (obj['conversationId'] ?? '').toString();

    return (data: list, page: p, limit: l, total: t, conversationId: cid);
  }

  Future<Message> sendMessage({
    required String toUserId,
    required String body,
  }) async {
    final res = await _post(
      '/api/sendMessage',
      body: jsonEncode({'toUserId': toUserId, 'body': body}),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw 'POST /api/sendMessage -> ${res.statusCode} ${res.body}';
    }
    final j = _decode<Map<String, dynamic>>(res);
    return Message.fromJson(j);
  }

  Future<void> markRead(String conversationId) async {
    final res = await _post('/api/markRead', body: jsonEncode({'conversationId': conversationId}));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw 'POST /api/markRead -> ${res.statusCode} ${res.body}';
    }
  }

  Future<({int total, int threads})> getUnreadCount() async {
    final res = await _get('/api/unreadCount');
    if (res.statusCode != 200) {
      throw 'GET /api/unreadCount -> ${res.statusCode} ${res.body}';
    }
    final j = _decode<Map<String, dynamic>>(res);
    final total = _toInt(j['unread']);
    final threads = _toInt(j['threads']);
    return (total: total, threads: threads);
  }
}
