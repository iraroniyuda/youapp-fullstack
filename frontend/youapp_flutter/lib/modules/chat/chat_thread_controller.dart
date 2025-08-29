import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/message.dart';
import '../../data/services/chat_api.dart';

class ChatArgs {
  final String peerId;
  final String peerName;
  final String? peerAvatar;
  ChatArgs({required this.peerId, required this.peerName, this.peerAvatar});
}

class ChatThreadController extends GetxController {
  final ChatApi _api = ChatApi();

  late final String peerId;
  late final String peerName;
  String? peerAvatar;

  final messages = <Message>[].obs;
  final isLoading = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;
  final limit = 30;
  String? conversationId;

  final inputCtl = TextEditingController();
  final scrollCtl = ScrollController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as ChatArgs;
    peerId = args.peerId;
    peerName = args.peerName;
    peerAvatar = args.peerAvatar;
    loadFirst();
    scrollCtl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!hasMore.value || isLoading.value) return;
    if (scrollCtl.position.pixels <= 120) {
      loadMore();
    }
  }

  Future<void> loadFirst() async {
    isLoading.value = true;
    try {
      page.value = 1;
      final resp = await _api.viewMessages(peerId: peerId, page: page.value, limit: limit);
      messages.assignAll(resp.data); 
      conversationId = resp.conversationId;
      hasMore.value = resp.data.length >= limit;
      await Future.delayed(const Duration(milliseconds: 50));
      if (scrollCtl.hasClients) {
        scrollCtl.jumpTo(scrollCtl.position.maxScrollExtent);
      }
    } catch (e) {
      Get.snackbar('Error', '$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!hasMore.value) return;
    isLoading.value = true;
    try {
      final nextPage = page.value + 1;
      final resp = await _api.viewMessages(
        peerId: peerId,
        conversationId: conversationId,
        page: nextPage,
        limit: limit,
      );
      messages.insertAll(0, resp.data);
      page.value = nextPage;
      hasMore.value = resp.data.length >= limit;
    } catch (e) {
      Get.snackbar('Error', '$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> send() async {
    final text = inputCtl.text.trim();
    if (text.isEmpty || isLoading.value) return;
    isLoading.value = true;
    try {
      final sent = await _api.sendMessage(toUserId: peerId, body: text);
      inputCtl.clear();
      messages.add(sent);
      await Future.delayed(const Duration(milliseconds: 20));
      if (scrollCtl.hasClients) {
        scrollCtl.animateTo(
          scrollCtl.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      Get.snackbar('Send failed', '$e');
    } finally {
      isLoading.value = false;
    }
  }
}
