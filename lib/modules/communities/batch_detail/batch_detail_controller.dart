import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../constant/storage_constant.dart';
import '../../../core/services/app_cache_service.dart';
import '../../../data/models/batch_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/repositories/batch_repo.dart';

/// Pure ChangeNotifier — not registered with GetX.
/// Created once in onGenerateRoute, listened to by AnimatedBuilder.
///
/// When the logged-in user is a TEACHER → fetches /batch/details and shows
/// the list of students (existing behaviour).
///
/// When the logged-in user is a STUDENT → fetches /student/batch-details
/// and shows the list of teachers in the batch.
class BatchDetailController extends ChangeNotifier {

  final BatchModel batch;
  final BatchRepo _batchRepo;
  final AppCacheService _cache;
  final bool isStudent;

  BatchDetailController(this.batch)
      : _batchRepo = Get.find<BatchRepo>(),
        _cache     = Get.find<AppCacheService>(),
        isStudent  = (Get.find<SharedPreferences>()
            .getString(StorageConstants.role) ?? 'student') == 'student' {
    _loadData();
  }

  // ── Teacher view: list of students ────────────────────────────────────────
  List<StudentModel> _allStudents = [];
  List<StudentModel> students     = [];

  // ── Student view: list of teachers in this batch ──────────────────────────
  List<TeacherBrief> teachers = [];

  String searchQuery = "";

  bool isLoading   = false;
  bool isOffline   = false;
  String? errorMessage;

  // ─── LOAD ─────────────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    if (isStudent) {
      await _loadTeachers();
    } else {
      await _loadStudents();
    }
  }

  // ── Teacher side: students ────────────────────────────────────────────────

  Future<void> _loadStudents() async {
    final cached = await _cache.loadBatchStudents(batch.id);
    if (cached.isNotEmpty) {
      _setAllStudents(cached);
    } else {
      isLoading = true;
      notifyListeners();
    }
    await _syncStudents();
    isLoading = false;
    notifyListeners();
  }

  Future<void> _syncStudents() async {
    errorMessage = null;
    try {
      final response = await _batchRepo.getBatchDetails(batch.id);

      log("Batch Detail status: ${response.statusCode}");

      dynamic body = response.body;
      if (body is String) body = jsonDecode(body);

      if (response.statusCode == 200 &&
          body != null &&
          body["success"] == true) {

        final data        = body["data"] as Map<String, dynamic>;
        final rawStudents = data["students"] as List? ?? [];

        _setAllStudents(rawStudents.cast<Map<String, dynamic>>());
        isOffline = false;

        final cacheRaw = _allStudents.map((s) => {
          'id':            s.id,
          'name':          s.name,
          'erp_id':        s.erpId,
          'standard':      s.standard,
          if (s.profileImage != null) 'profile_image': s.profileImage,
        }).toList();
        _cache.saveBatchStudents(batch.id, cacheRaw);

      } else {
        errorMessage = "Failed to load (${response.statusCode})";
        log("Batch detail failed: $body");
      }
    } catch (e, stack) {
      log("Batch detail error: $e\n$stack");
      isOffline    = _allStudents.isEmpty;
      if (_allStudents.isEmpty) errorMessage = "Something went wrong";
    }
    notifyListeners();
  }

  void _setAllStudents(List<Map<String, dynamic>> raw) {
    _allStudents = raw.map((e) => StudentModel.fromJson(e)).toList();
    _filterStudents();
  }

  void _filterStudents() {
    if (searchQuery.isEmpty) {
      students = List<StudentModel>.from(_allStudents);
    } else {
      students = _allStudents.where((s) =>
      s.name.toLowerCase().contains(searchQuery) ||
          s.erpId.toLowerCase().contains(searchQuery) ||
          s.standard.toLowerCase().contains(searchQuery)).toList();
    }
  }

  // ── Student side: teachers ────────────────────────────────────────────────

  Future<void> _loadTeachers() async {
    isLoading = true;
    notifyListeners();
    await _syncTeachers();
    isLoading = false;
    notifyListeners();
  }

  Future<void> _syncTeachers() async {
    errorMessage = null;
    try {
      final response = await _batchRepo.getStudentBatchDetails(batch.id);

      log("Student Batch Detail status: ${response.statusCode}");

      dynamic body = response.body;
      if (body is String) body = jsonDecode(body);

      if (response.statusCode == 200 &&
          body != null &&
          (body["success"] == true || body["message"] != null)) {

        // Response shape: { data: { Batch: { Teachers: [{id, name}] } } }
        final data     = body["data"]  as Map<String, dynamic>?;
        final batchObj = data?["Batch"] as Map<String, dynamic>?;
        final rawTeachers = batchObj?["Teachers"] as List? ?? [];

        teachers = rawTeachers
            .whereType<Map<String, dynamic>>()
            .map((t) => TeacherBrief.fromJson(t))
            .toList();

        isOffline = false;

      } else {
        errorMessage = "Failed to load (${response.statusCode})";
        log("Student batch detail failed: $body");
      }
    } catch (e, stack) {
      log("Student batch detail error: $e\n$stack");
      isOffline    = teachers.isEmpty;
      if (teachers.isEmpty) errorMessage = "Something went wrong";
    }
    notifyListeners();
  }

  void _filterTeachers() {
    // Teachers list is small — no client-side filter needed.
    // Search bar is hidden for students (see view).
    notifyListeners();
  }

  // ─── SEARCH (teacher view only) ───────────────────────────────────────────

  void onSearch(String query) {
    searchQuery = query.trim().toLowerCase();
    if (!isStudent) _filterStudents();
    notifyListeners();
  }

  void clearSearch() {
    searchQuery = "";
    if (!isStudent) _filterStudents();
    notifyListeners();
  }

  bool get isSearching => searchQuery.isNotEmpty;

  // ─── REFRESH ──────────────────────────────────────────────────────────────

  Future<void> refresh() async {
    isOffline    = false;
    errorMessage = null;
    if (isStudent) {
      await _syncTeachers();
    } else {
      await _syncStudents();
    }
  }
}