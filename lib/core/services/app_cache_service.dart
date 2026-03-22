import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppCacheService extends GetxService {
  final SharedPreferences _prefs;
  AppCacheService(this._prefs);

  // ─── GENERIC ──────────────────────────────────────────────────────────────

  Future<void> _set(String key, List<Map<String, dynamic>> data) async {
    try {
      await _prefs.setString(key, jsonEncode(data));
    } catch (e) {
      log('AppCache set error [$key]: $e');
    }
  }

  List<Map<String, dynamic>> _get(String key) {
    try {
      final raw = _prefs.getString(key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw) as List;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      log('AppCache get error [$key]: $e');
      return [];
    }
  }

  bool has(String key) =>
      _prefs.containsKey(key) && (_prefs.getString(key)?.isNotEmpty ?? false);

  // ─── TEACHER BATCHES ──────────────────────────────────────────────────────

  static const _keyTeacherBatches = 'cache_batches_teacher';

  Future<void> saveBatches(List<Map<String, dynamic>> b) =>
      _set(_keyTeacherBatches, b);

  List<Map<String, dynamic>> loadBatches() => _get(_keyTeacherBatches);

  // ─── STUDENT BATCHES ──────────────────────────────────────────────────────

  static const _keyStudentBatches = 'cache_batches_student';

  Future<void> saveStudentBatches(List<Map<String, dynamic>> b) =>
      _set(_keyStudentBatches, b);

  List<Map<String, dynamic>> loadStudentBatches() => _get(_keyStudentBatches);

  // ─── NOTICES ──────────────────────────────────────────────────────────────

  static const _keyNotices = 'cache_notices';

  Future<void> saveNotices(List<Map<String, dynamic>> n) =>
      _set(_keyNotices, n);

  List<Map<String, dynamic>> loadNotices() => _get(_keyNotices);

  // ─── STUDENTS ─────────────────────────────────────────────────────────────

  static const _keyStudents = 'cache_students';

  Future<void> saveStudents(List<Map<String, dynamic>> s) =>
      _set(_keyStudents, s);

  List<Map<String, dynamic>> loadStudents() => _get(_keyStudents);

  String _keyBatchStudents(int batchId) => 'cache_batch_$batchId';

  Future<void> saveBatchStudents(int id, List<Map<String, dynamic>> s) =>
      _set(_keyBatchStudents(id), s);

  List<Map<String, dynamic>> loadBatchStudents(int id) =>
      _get(_keyBatchStudents(id));

  // ─── CHATS ────────────────────────────────────────────────────────────────

  static const _keyChats = 'cache_chats';

  Future<void> saveChats(List<Map<String, dynamic>> c) =>
      _set(_keyChats, c);

  List<Map<String, dynamic>> loadChats() => _get(_keyChats);

  // ─── CLEAR ALL ────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    final keys = _prefs
        .getKeys()
        .where((k) => k.startsWith('cache_') || k.startsWith('chat_cache_'))
        .toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
    log('AppCacheService: all cache cleared');
  }


// ─── STUDENT NOTICES ─────────────────────────

  static const _keyStudentNotices = 'cache_notices_student';

  Future<void> saveStudentNotices(List<Map<String, dynamic>> n) =>
      _set(_keyStudentNotices, n);

  List<Map<String, dynamic>> loadStudentNotices() =>
      _get(_keyStudentNotices);
}