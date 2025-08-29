import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import 'chat_thread_controller.dart';

class ChatThreadPage extends StatelessWidget {
  const ChatThreadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ChatThreadController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF23313D),
              backgroundImage: (c.peerAvatar != null && c.peerAvatar!.isNotEmpty)
                  ? NetworkImage(c.peerAvatar!) as ImageProvider
                  : null,
              child: (c.peerAvatar == null || c.peerAvatar!.isEmpty)
                  ? const Icon(Icons.person, size: 18)
                  : null,
            ),
            const SizedBox(width: 8),
            Text(c.peerName, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final items = c.messages;
              if (items.isEmpty && c.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView.builder(
                controller: c.scrollCtl,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final m = items[i];
                  final mine = _mine(m);
                  return Align(
                    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      constraints: const BoxConstraints(maxWidth: 320),
                      decoration: BoxDecoration(
                        color: mine ? AppTheme.golden.withOpacity(0.18) : const Color(0xFF1B2730),
                        border: Border.all(color: const Color(0xFF2A3540)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(m.body),
                    ),
                  );
                },
              );
            }),
          ),
          const _InputBar(),
        ],
      ),
    );
  }

  bool _mine(dynamic m) {
    return false;
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatThreadController>();
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: const BoxDecoration(color: Color(0xFF0F141A)),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: c.inputCtl,
                minLines: 1,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Message...',
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFF1B2730),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: Color(0xFF2A3540)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Obx(() => IconButton(
                  onPressed: c.isLoading.value ? null : c.send,
                  icon: const Icon(Icons.send_rounded),
                )),
          ],
        ),
      ),
    );
  }
}
