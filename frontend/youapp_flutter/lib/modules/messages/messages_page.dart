import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/conversation.dart';
import '../../data/models/message.dart';
import '../../data/services/chat_api.dart';
import '../../widgets/frosted_card.dart'; // ⬅️ import
import '../shell/shell_controller.dart';
import 'chat_page.dart';

class MessagesController extends GetxController {
  final items = <Conversation>[].obs;
  final isLoading = false.obs;
  final _api = ChatApi();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      items.assignAll(await _api.getConversations());
      if (Get.isRegistered<ShellController>()) {
        await Get.find<ShellController>().refreshUnread();
      }
    } finally {
      isLoading.value = false;
    }
  }
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(MessagesController(), permanent: true);
    return Obx(() {
      if (c.isLoading.value && c.items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (c.items.isEmpty) {
        return RefreshIndicator(
          onRefresh: c.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 120),
              Center(child: Text('No conversations yet', style: TextStyle(color: AppTheme.subtext))),
            ],
          ),
        );
      }

      return Stack(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF0F141A), Color(0xFF0B1015)],
              ),
            ),
          ),
          RefreshIndicator(
            onRefresh: c.load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: c.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final it = c.items[i];
                final peer = it.peer;
                final Message? last = it.last;

                final name = (peer.displayName?.isNotEmpty ?? false)
                    ? peer.displayName!
                    : (peer.username ?? 'User');

                final bool isOutgoing = last != null && last.fromUser != peer.id;

                final previewText = last == null
                    ? 'Start chatting'
                    : isOutgoing
                        ? 'You: ${last.body}'
                        : last.body;

                final trailingTime = (last?.createdAt != null) ? _hhmm(last!.createdAt) : '';

                final tile = ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  leading: CircleAvatar(
                    backgroundImage: (peer.avatarUrl?.isNotEmpty ?? false)
                        ? NetworkImage(peer.avatarUrl!)
                        : null,
                    child: (peer.avatarUrl?.isNotEmpty ?? false) ? null : const Icon(Icons.person),
                  ),
                  title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Row(
                    children: [
                      if (isOutgoing && last != null) ...[
                        _miniStatusIcon(last),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          previewText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.subtext),
                        ),
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(trailingTime, style: const TextStyle(fontSize: 11, color: AppTheme.subtext)),
                      const SizedBox(height: 6),
                      if (it.unread > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('${it.unread}', style: const TextStyle(fontSize: 11, color: Colors.white)),
                        ),
                    ],
                  ),
                );

                return FrostedCard(
                  child: tile,
                  onTap: () async {
                    final result = await Get.to(() => ChatPage(
                          peerId: peer.id!,
                          peerName: name,
                          peerAvatar: peer.avatarUrl,
                          knownConversationId: it.id,
                        ));
                    if (result == true) {
                      await c.load();
                    }
                  },
                  sigma: 14,
                  overlayOpacity: 0.12,
                  borderColor: const Color(0x22FFFFFF),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}


String _hhmm(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

Widget _miniStatusIcon(Message m) {
  if (m.readAt != null || (m.status ?? '') == 'read') {
    return const Icon(Icons.done_all, size: 16, color: Colors.blueAccent);
  }
  if (m.deliveredAt != null || (m.status ?? '') == 'delivered') {
    return const Icon(Icons.done_all, size: 16, color: Colors.black87);
  }
  return const Icon(Icons.done, size: 16, color: Colors.black87);
}
