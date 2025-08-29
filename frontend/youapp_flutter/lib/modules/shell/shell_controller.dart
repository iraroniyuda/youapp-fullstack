// lib/modules/shell/shell_controller.dart
import 'dart:async';

import 'package:get/get.dart';

import '../../data/services/chat_api.dart';

class ShellController extends GetxController {
  final index = 0.obs;

  final unreadMessages = 0.obs;
  final unreadThreads  = 0.obs;

  final _api = ChatApi();
  Timer? _timer;

  void setIndex(int i) => index.value = i;

  Future<void> refreshUnread() async {
    try {
      final r = await _api.getUnreadCount();
      unreadMessages.value = r.total;
      unreadThreads.value  = r.threads;
    } catch (_) {/* ignore */}
  }

  void startPollingUnread() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => refreshUnread());
    refreshUnread();
  }

  @override
  void onInit() {
    super.onInit();
    startPollingUnread();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
