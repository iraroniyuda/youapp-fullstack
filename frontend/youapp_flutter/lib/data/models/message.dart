// lib/data/models/message.dart
class Message {
  final String id;
  final String conversationId;
  final String fromUser;
  final String toUser;
  final String body;

  final DateTime createdAt;
  final DateTime? sentAt;
  final DateTime? deliveredAt;
  final DateTime? readAt;

  final String? status;

  Message({
    required this.id,
    required this.conversationId,
    required this.fromUser,
    required this.toUser,
    required this.body,
    required this.createdAt,
    this.sentAt,
    this.deliveredAt,
    this.readAt,
    this.status,
  });

  Message copyWith({
    String? id,
    String? conversationId,
    String? fromUser,
    String? toUser,
    String? body,
    DateTime? createdAt,
    DateTime? sentAt,
    DateTime? deliveredAt,
    DateTime? readAt,
    String? status,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      fromUser: fromUser ?? this.fromUser,
      toUser: toUser ?? this.toUser,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      sentAt: sentAt ?? this.sentAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
      status: status ?? this.status,
    );
  }


  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is int) {
      // epoch s / ms
      final isMs = v.abs() >= 1000000000000;
      return DateTime.fromMillisecondsSinceEpoch(isMs ? v : v * 1000);
    }
    final s = v.toString().trim();
    if (s.isEmpty) return null;
    // coba parse ISO/string
    try {
      return DateTime.parse(s);
    } catch (_) {
      try {
        final m = v as Map<String, dynamic>;
        return _parseDate(m['\$date']);
      } catch (_) {
        return null;
      }
    }
  }

  static String _pick(Map<String, dynamic> j, String a, [String? b, String? c]) {
    if (j[a] != null) return j[a].toString();
    if (b != null && j[b] != null) return j[b].toString();
    if (c != null && j[c] != null) return j[c].toString();
    return '';
  }

  factory Message.fromJson(Map<String, dynamic> j) {
    final id = _pick(j, 'id', '_id');
    final cid = _pick(j, 'conversationId', 'cid');
    final from = _pick(j, 'fromUser', 'from');
    final to = _pick(j, 'toUser', 'to');
    final body = (j['body'] ?? '').toString();

    final created =
        _parseDate(j['createdAt']) ?? _parseDate(j['sentAt']) ?? DateTime.now();
    final sentAt = _parseDate(j['sentAt']);
    final deliveredAt = _parseDate(j['deliveredAt']);
    final readAt = _parseDate(j['readAt']);

    final status = (j['status'] ?? '').toString().isEmpty ? null : j['status'].toString();

    return Message(
      id: id,
      conversationId: cid,
      fromUser: from,
      toUser: to,
      body: body,
      createdAt: created,
      sentAt: sentAt,
      deliveredAt: deliveredAt,
      readAt: readAt,
      status: status,
    );
  }

  Map<String, dynamic> toJson() {
    String? d(DateTime? x) => x?.toIso8601String();
    return {
      'id': id,
      'conversationId': conversationId,
      'fromUser': fromUser,
      'toUser': toUser,
      'body': body,
      'createdAt': d(createdAt),
      if (sentAt != null) 'sentAt': d(sentAt),
      if (deliveredAt != null) 'deliveredAt': d(deliveredAt),
      if (readAt != null) 'readAt': d(readAt),
      if (status != null) 'status': status,
    };
  }
}
