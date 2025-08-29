import 'package:get/get.dart';

import '../../data/models/profile.dart';
import '../../data/services/profile_api.dart';

class ProfileController extends GetxController {
  final profile = Rxn<Profile>();
  // Mirror reaktif untuk chip UI agar perubahan langsung tampil, termasuk dari kosong
  final interests = <String>[].obs;

  final isAboutEditing = false.obs;
  final isInterestEditing = false.obs;

  final _api = ProfileApi();

  @override
  void onInit() {
    super.onInit();
    load(silent: true);
  }

  Future<void> load({bool silent = false}) async {
    try {
      final p = await _api.getProfile();
      // Ganti instance -> trigger Obx
      profile.value = p;
      // Sinkronkan mirror RxList agar UI chips langsung kebaca
      interests.assignAll(p.interests ?? []);
    } catch (e) {
      if (!silent) Get.snackbar('Error', '$e');
    }
  }

  /// Simpan perubahan profile.
  /// Jika `next.interests` tidak diisi, kita kirim dari mirror `interests` supaya konsisten.
  Future<void> save(Profile next) async {
    try {
      // pastikan interests ikut terisi (pakai mirror bila tidak di-override)
      final merged = next.copyWith(interests: next.interests?.toList() ?? interests.toList());

      final p = await _api.updateProfile(merged);

      // Replace instance + sinkron mirror list
      profile.value = p;
      interests.assignAll(p.interests ?? []);

      Get.snackbar('Saved', 'Profile updated');
    } catch (e) {
      Get.snackbar('Save failed', '$e');
    }
  }

  // Utility untuk edit interest secara lokal (tanpa reload), tinggal panggil save() untuk commit
  void addInterestLocally(String tag) {
    final t = tag.trim();
    if (t.isEmpty) return;
    if (!interests.contains(t)) interests.add(t);
  }

  void removeInterestLocally(String tag) {
    interests.remove(tag);
  }

  void setInterestsLocally(Iterable<String> tags) {
    interests.assignAll(tags.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList());
  }

  void toggleAboutEdit() => isAboutEditing.toggle();
  void toggleInterestEdit() => isInterestEditing.toggle();

  void closeEdits() {
    isAboutEditing.value = false;
    isInterestEditing.value = false;
  }

  void ensureLoaded() {
    if (profile.value == null) load(silent: true);
  }

  bool get hasAboutData {
    final p = profile.value;
    if (p == null) return false;
    return p.birthday != null ||
        (p.horoscope?.isNotEmpty ?? false) ||
        (p.zodiac?.isNotEmpty ?? false) ||
        p.heightCm != null ||
        p.weightKg != null;
  }
}
