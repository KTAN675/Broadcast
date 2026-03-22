import 'dart:convert';
import 'dart:developer';
import 'package:broadcast/utils/app_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../core/services/app_cache_service.dart';
import '../../../data/models/notice_model.dart';
import '../../../data/repositories/reminder_repo.dart';

/// Pure ChangeNotifier — created once in the route, never registered with GetX.
/// AnimatedBuilder listens directly — no GetBuilder, no double-onInit.
class RemindersController extends ChangeNotifier {

  final ReminderRepo    _reminderRepo = Get.find<ReminderRepo>();
  final AppCacheService _cache        = Get.find<AppCacheService>();

  List<NoticeModel> reminders = [];
  bool isLoading = false;
  bool isSending = false;
  bool isOffline = false;

  RemindersController() {
    _loadReminders();
  }

  // ─── LOAD ─────────────────────────────────────────────────────────────────

  Future<void> _loadReminders() async {
    final cached = await _cache.loadNotices();
    if (cached.isNotEmpty) {
      _apply(cached);
    } else {
      isLoading = true;
      notifyListeners();
    }
    await _sync();
    isLoading = false;
    notifyListeners();
  }

  Future<void> _sync() async {
    try {
      final response = await _reminderRepo.getNotices();

      dynamic body = response.body;
      if (body is String) body = jsonDecode(body);

      if (response.statusCode == 200 &&
          body != null &&
          body["success"] == true) {

        final List data = body["notices"] ?? [];
        final raw = data.cast<Map<String, dynamic>>();

        // Save fresh data — this REPLACES the cache entirely so stale
        // notices that no longer exist in the backend are removed
        await _cache.saveNotices(raw);
        _apply(raw);
        isOffline = false;
        log("Reminders loaded: ${reminders.length}");

      } else {
        log("Reminder API failed: ${response.statusCode}");
      }
    } catch (e) {
      log("Reminder sync error: $e");
      isOffline = reminders.isEmpty;
    }
  }

  void _apply(List<Map<String, dynamic>> raw) {
    reminders = raw.map((e) => NoticeModel.fromJson(e)).toList();
    notifyListeners();
  }

  Future<void> refresh() async {
    isOffline = false;
    await _sync();
    notifyListeners();
  }

  // ─── SEND REMINDER ────────────────────────────────────────────────────────

  Future<void> sendReminder(int noticeId) async {
    if (isSending) return;
    isSending = true;
    notifyListeners();

    try {
      final response = await _reminderRepo.sendReminder(noticeId);
      dynamic body = response.body;
      if (body is String) body = jsonDecode(body);

      if (response.statusCode == 200 &&
          body != null &&
          body["success"] == true) {
        AppToast.show("Reminder sent successfully");
        log("Reminder sent: ${body["data"]?["title"]}");
      } else {
        AppToast.show("Failed to send reminder");
        log("Send reminder failed: ${response.statusCode}");
      }
    } catch (e) {
      AppToast.show("Something went wrong");
      log("Send reminder error: $e");
    }

    isSending = false;
    notifyListeners();
  }
}