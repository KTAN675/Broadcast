import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant/storage_constant.dart';
import '../../../core/services/app_cache_service.dart';
import '../../../data/models/batch_model.dart';
import '../../../data/models/notice_model.dart';
import '../../../data/repositories/batch_repo.dart';
import '../../../data/repositories/reminder_repo.dart';
import '../chats/chats_controller.dart';

class UpdatesController extends GetxController {

  final BatchRepo       batchRepo    = Get.find<BatchRepo>();
  final ReminderRepo    reminderRepo = Get.find<ReminderRepo>();
  final AppCacheService _cache       = Get.find<AppCacheService>();

  late final bool isStudent;

  int totalStudents = 0;
  int totalBatches  = 0;

  List<BatchModel>  batches       = [];
  List<NoticeModel> latestNotices = [];

  bool isLoading       = false;
  bool isNoticeLoading = false;
  bool isOffline       = false;

  @override
  void onInit() {
    super.onInit();

    final prefs = Get.find<SharedPreferences>();
    isStudent =
        (prefs.getString(StorageConstants.role) ?? "student") == "student";

    fetchBatches();
    fetchNotices();
  }

  // ─── BATCHES ─────────────────────────────────────────

  Future<void> fetchBatches() async {

    final cached = isStudent
        ? await _cache.loadStudentBatches()
        : await _cache.loadBatches();

    if (cached.isNotEmpty) {
      log("fetchBatches: loading from CACHE (${cached.length} items)");
      _applyBatches(cached);
    } else {
      isLoading = true;
      update();
    }

    try {
      final response = isStudent
          ? await batchRepo.getStudentBatches()
          : await batchRepo.getTeacherBatches();

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["success"] == true) {

        final List data = response.body["batches"] ?? [];
        final raw = data.cast<Map<String, dynamic>>();

        _applyBatches(raw);

        if (isStudent) {
          _cache.saveStudentBatches(raw);
        } else {
          _cache.saveBatches(raw);
        }

        isOffline = false;
      }

    } catch (e) {
      log("Batch error: $e");
      if (batches.isEmpty) isOffline = true;
    }

    isLoading = false;
    update();
  }

  void _applyBatches(List<Map<String, dynamic>> raw) {
    log("_applyBatches called with ${raw.length} items");
    for (final r in raw) {
      log("  RAW id=${r['id']} name=${r['name']} profile_image=${r['profile_image']}");
    }

    batches       = raw.map((e) => BatchModel.fromJson(e)).toList();
    totalBatches  = batches.length;
    totalStudents = batches.fold(0, (sum, b) => sum + b.studentCount);

    for (final b in batches) {
      log("  MODEL id=${b.id} name=${b.name} profileImage=${b.profileImage}");
    }

    // Kick ChatsController to re-render so batch avatars resolve immediately
    if (Get.isRegistered<ChatsController>()) {
      Get.find<ChatsController>().update();
    }
  }

  // ─── NOTICES ─────────────────────────────────────────

  Future<void> fetchNotices() async {

    final cached = isStudent
        ? await _cache.loadStudentNotices()
        : await _cache.loadNotices();

    if (cached.isNotEmpty) {
      _applyNotices(cached);
    } else {
      isNoticeLoading = true;
      update();
    }

    try {
      final response = await reminderRepo.getNotices();

      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["success"] == true) {

        final List data = response.body["notices"] ?? [];
        final raw = data.cast<Map<String, dynamic>>();

        _applyNotices(raw);

        if (isStudent) {
          _cache.saveStudentNotices(raw);
        } else {
          _cache.saveNotices(raw);
        }
      }

    } catch (e) {
      log("Notice fetch error: $e");
    }

    isNoticeLoading = false;
    update();
  }

  void _applyNotices(List<Map<String, dynamic>> raw) {
    var notices = raw.map((e) => NoticeModel.fromJson(e)).toList();
    notices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    latestNotices = notices.take(3).toList();
  }
}