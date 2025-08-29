import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/message.dart';
import '../../data/services/chat_api.dart';
import '../shell/shell_controller.dart'; 

class ChatController extends GetxController {
  final String peerId;
  final String? knownConversationId;

  ChatController({required this.peerId, this.knownConversationId});

  final items = <Message>[].obs;
  final isLoading = false.obs;
  final textCtl = TextEditingController();
  final _api = ChatApi();

  String? conversationId;

  @override
  void onInit() {
    super.onInit();
    conversationId = knownConversationId;
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final res = await _api.viewMessages(
        peerId: conversationId == null ? peerId : null,
        conversationId: conversationId,
        page: 1,
        limit: 200,
      );
      conversationId = res.conversationId.isNotEmpty ? res.conversationId : conversationId;
      items.assignAll(res.data);

      if (conversationId != null) {
        await _api.markRead(conversationId!);
        if (Get.isRegistered<ShellController>()) {
          await Get.find<ShellController>().refreshUnread();
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> send() async {
    final body = textCtl.text.trim();
    if (body.isEmpty) return;
    textCtl.clear();
    final msg = await _api.sendMessage(toUserId: peerId, body: body);
    items.add(msg);
    await Future.delayed(const Duration(milliseconds: 50));
  }


  Future<void> markReadIfPossible() async {
    if (conversationId != null) {
      await _api.markRead(conversationId!);
      if (Get.isRegistered<ShellController>()) {
        await Get.find<ShellController>().refreshUnread();
      }
    }
}

}

class ChatPage extends StatelessWidget {
  final String peerId;
  final String peerName;
  final String? peerAvatar;
  final String? knownConversationId;

  const ChatPage({
    super.key,
    required this.peerId,
    required this.peerName,
    this.peerAvatar,
    this.knownConversationId,
  });

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ChatController(peerId: peerId, knownConversationId: knownConversationId));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Get.back(result: true)), 
        title: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundImage: (peerAvatar?.isNotEmpty ?? false) ? NetworkImage(peerAvatar!) : null,
              child: (peerAvatar?.isNotEmpty ?? false) ? null : const Icon(Icons.person, size: 16),
            ),
            const SizedBox(width: 8),
            Text(peerName, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (c.isLoading.value && c.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              final decorated = _decorateWithDateHeaders(c.items);
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                itemCount: decorated.length,
                itemBuilder: (_, i) {
                  final it = decorated[i];
                  if (it is _DateHeader) {
                    return _dateHeader(it.label);
                  }
                  final m = it as Message;
                  final isMe = m.fromUser != peerId;
                  return _bubble(m, isMe);
                },
              );
            }),
          ),
          SafeArea(
            top: false,
            child: Row(
              children: [
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: c.textCtl,
                    decoration: const InputDecoration(
                      hintText: 'Write a message…',
                      filled: true,
                      fillColor: Color(0xFF0F141A),
                      border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.all(Radius.circular(12))),
                    ),
                    onSubmitted: (_) => c.send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: c.send,
                  icon: const Icon(Icons.send),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppTheme.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(text, style: const TextStyle(color: AppTheme.subtext, fontWeight: FontWeight.w700)),
          ),
          const Expanded(child: Divider(color: AppTheme.border)),
        ],
      ),
    );
  }

  Widget _bubble(Message m, bool isMe) {
    final time = _fmtTime(m.createdAt);
    final status = _statusIcon(m);

    final bg = isMe ? AppTheme.golden : const Color(0xFF1B2730);
    final fg = isMe ? Colors.black : Colors.white;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Text(m.body, style: TextStyle(color: fg)),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(time, style: TextStyle(fontSize: 10, color: fg.withOpacity(0.75))),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  status,
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Icon _statusIcon(Message m) {
    if (m.readAt != null || (m.status ?? '') == 'read') {
      return const Icon(Icons.done_all, size: 16, color: Colors.blueAccent);
    }
    if (m.deliveredAt != null || (m.status ?? '') == 'delivered') {
      return const Icon(Icons.done_all, size: 16, color: Colors.black87);
    }
    return const Icon(Icons.done, size: 16, color: Colors.black87);
  }

  String _fmtTime(DateTime dt) {
    final l = dt.toLocal();
    final h = l.hour.toString().padLeft(2, '0');
    final m = l.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  List<Object> _decorateWithDateHeaders(List<Message> list) {
    final out = <Object>[];
    String? lastKey;
    for (final m in list) {
      final key = _dayKey(m.createdAt);
      if (key != lastKey) {
        out.add(_DateHeader(_dateLabel(m.createdAt)));
        lastKey = key;
      }
      out.add(m);
    }
    return out;
  }

  String _dayKey(DateTime d) {
    final l = d.toLocal();
    return '${l.year}-${l.month}-${l.day}';
  }

  String _dateLabel(DateTime d) {
    final l = d.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final ld = DateTime(l.year, l.month, l.day);
    if (sameDay(ld, today)) return 'Today';
    if (sameDay(ld, yesterday)) return 'Yesterday';

    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const weekdays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final wd = weekdays[(l.weekday + 6) % 7];
    final mon = months[l.month - 1];
    return '$wd, ${l.day} $mon ${l.year}';
  }
}

class _DateHeader {
  final String label;
  _DateHeader(this.label);
}
