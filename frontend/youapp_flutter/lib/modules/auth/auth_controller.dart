import 'package:get/get.dart';

import '../../app_routes.dart';
import '../../data/models/profile.dart';
import '../../data/services/auth_api.dart';
import '../../data/services/profile_api.dart';
import '../../data/storage/auth_store.dart';
import '../profile/profile_controller.dart';

class AuthController extends GetxController {
  final email = ''.obs;
  final password = ''.obs;

  final isLoading = false.obs;
  final obscure = true.obs;

  final _api = AuthApi();

  Future<void> login() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final token = await _api.login(email.value.trim(), password.value);
      await AuthStore.instance.setToken(token);

      if (Get.isRegistered<ProfileController>()) {
        await Get.find<ProfileController>().load(silent: true);
      }

      Get.offAllNamed(AppRoutes.home);
      Get.snackbar('Success', 'Logged in');
    } catch (e) {
      Get.snackbar('Login failed', '$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String username) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _api.register(email.value.trim(), username.trim(), password.value);
      final token = await _api.login(email.value.trim(), password.value);
      await AuthStore.instance.setToken(token);

      try {
        await ProfileApi().updateProfile(Profile(username: username.trim()));
      } catch (_) {}

      if (Get.isRegistered<ProfileController>()) {
        await Get.find<ProfileController>().load(silent: true);
      }

      Get.offAllNamed(AppRoutes.home);
      Get.snackbar('Welcome', 'Account created');
    } catch (e) {
      Get.snackbar('Register failed', '$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      await AuthStore.instance.clear();
      Get.offAllNamed(AppRoutes.login);
    } finally {
      isLoading.value = false;
    }
  }
}
