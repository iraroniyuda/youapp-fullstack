// lib/data/models/conversation.dart
import 'message.dart';
import 'profile.dart';

class Conversation {
  final String id;
  final Profile peer;
  final Message? last;
  final int unread;

  Conversation({
    required this.id,
    required this.peer,
    this.last,
    this.unread = 0,
  });

  factory Conversation.fromJson(Map<String, dynamic> j) => Conversation(
    id: (j['id'] ?? j['_id'] ?? j['conversationId']).toString(),
    peer: Profile.fromJson(j['peer'] ?? {}),
    last: j['last'] != null ? Message.fromJson(j['last']) : null,
    unread: (j['unread'] ?? 0) as int,
  );
}
