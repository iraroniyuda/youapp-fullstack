import 'package:get/get.dart';

import '../../data/models/profile.dart';
import '../../data/services/home_api.dart';

class HomeController extends GetxController {
  final items = <Profile>[].obs;

  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final hasMore = true.obs;

  final _api = HomeApi();

  int _page = 1;
  final int _limit = 20;

  @override
  void onInit() {
    super.onInit();
    loadInitial();
  }

  Future<void> loadInitial() async {
    if (isLoading.value) return;
    isLoading.value = true;
    _page = 1;
    try {
      final data = await _api.fetchFeed(page: _page, limit: _limit);
      items.assignAll(data);
      hasMore.value = data.length == _limit;
    } catch (e) {
      hasMore.value = false;
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshFeed() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    _page = 1;
    try {
      final data = await _api.fetchFeed(page: _page, limit: _limit);
      items.assignAll(data);
      hasMore.value = data.length == _limit;
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || !hasMore.value) return;
    isLoading.value = true;
    try {
      _page += 1;
      final data = await _api.fetchFeed(page: _page, limit: _limit);
      items.addAll(data);
      hasMore.value = data.length == _limit;
    } catch (_) {
      _page -= 1;
    } finally {
      isLoading.value = false;
    }
  }
}
