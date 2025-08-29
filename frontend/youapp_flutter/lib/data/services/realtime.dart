import 'dart:async';
import 'dart:convert';
import 'dart:html' as html; // Web only

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../modules/messages/chat_page.dart';
import '../../modules/messages/messages_page.dart';
import '../../modules/shell/shell_controller.dart';
import '../storage/auth_store.dart';
import 'chat_api.dart';

class RealtimeService extends GetxService {
  html.EventSource? _es;
  Timer? _throttle;
  bool _connecting = false;

  String _origin(Uri u) => '${u.scheme}://${u.host}${u.hasPort ? ':${u.port}' : ''}';

  Future<void> connect() async {
    if (_connecting) return;
    _connecting = true;

    final token = await AuthStore.instance.token;
    if (token == null) { _connecting = false; return; }

    final api = ChatApi();
    final url = '${_origin(api.base)}/api/stream?token=$token';

    try { _es?.close(); } catch (_) {}
    _es = html.EventSource(url);

    void _refreshListsThrottled() {
      if (Get.isRegistered<ShellController>()) {
        Get.find<ShellController>().refreshUnread();
      }
      if (Get.isRegistered<MessagesController>()) {
        _throttle ??= Timer(const Duration(milliseconds: 350), () async {
          _throttle?.cancel(); _throttle = null;
          await Get.find<MessagesController>().load();
        });
      }
    }

    Future<void> _maybeRefreshOpenChat(String convId, {String? fromUser}) async {
      if (!Get.isRegistered<ChatController>()) return;
      final cc = Get.find<ChatController>();
      final isSame =
          (cc.conversationId != null && cc.conversationId == convId) ||
          (fromUser != null && cc.peerId == fromUser);
      if (isSame) {
        await cc.load();
        await cc.markReadIfPossible();
      }
    }

    void _popup(String message) {
      if (message.trim().isEmpty) return;
      Get.snackbar(
        'New message',
        message,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
        backgroundColor: const Color(0xCC1B2730),
        colorText: Colors.white,
      );
    }

    void handle(String type, dynamic data) async {
      final convId = (data['conversationId'] ?? '').toString();

      if (type == 'chat.new-message') {
        final from = (data['fromUser'] ?? '').toString();
        final body = (data['body'] ?? '').toString();
        final cc = Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
        final inSameChat = cc != null &&
            ((cc.conversationId != null && cc.conversationId == convId) || cc.peerId == from);
        if (!inSameChat) _popup(body);

        await _maybeRefreshOpenChat(convId, fromUser: from);
        _refreshListsThrottled();
      }

      if (type == 'messages.delivered') {
        await _maybeRefreshOpenChat(convId);
        _refreshListsThrottled();
      }

      if (type == 'message.read') {
        await _maybeRefreshOpenChat(convId);
        _refreshListsThrottled();
      }
    }

    _es!.onMessage.listen((evt) {
      try {
        final obj = jsonDecode(evt.data);
        final type = (obj['type'] ?? obj['event'] ?? 'message').toString();
        final data = obj['data'] ?? obj;
        handle(type, data);
      } catch (_) {}
    });

    _es!.addEventListener('chat.new-message', (e) {
      final ev = e as html.MessageEvent;
      handle('chat.new-message', jsonDecode(ev.data as String));
    });
    _es!.addEventListener('messages.delivered', (e) {
      final ev = e as html.MessageEvent;
      handle('messages.delivered', jsonDecode(ev.data as String));
    });
    _es!.addEventListener('message.read', (e) {
      final ev = e as html.MessageEvent;
      handle('message.read', jsonDecode(ev.data as String));
    });

    _es!.onError.listen((_) {
      try { _es?.close(); } catch (_) {}
      _es = null;
      _connecting = false;
      Future.delayed(const Duration(seconds: 3), connect);
    });

    _connecting = false;
  }

  @override
  void onClose() {
    try { _es?.close(); } catch (_) {}
    _throttle?.cancel();
    super.onClose();
  }
}
