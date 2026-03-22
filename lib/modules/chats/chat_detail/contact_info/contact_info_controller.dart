import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../constant/api_constant.dart';
import '../../../../constant/storage_constant.dart';
import '../../../../data/models/chat_model.dart';
import '../../../../data/repositories/chat_repo.dart';
import '../../../../data/repositories/student_repo.dart';
import '../../../../utils/app_toast.dart';

// ─── MODELS ───────────────────────────────────────────────────────────────────

class SharedBatch {
  final int id;
  final String name;
  SharedBatch({required this.id, required this.name});
  factory SharedBatch.fromJson(Map<String, dynamic> j) =>
      SharedBatch(id: j['id'] as int, name: j['name'] as String? ?? '');
}

class StudentProfile {
  final int id;
  final String name;
  final String erpId;
  final String phone;
  final String location;
  final String dateOfBirth;   // formatted: "17th March 2004"
  final String standard;
  final String? profileImageUrl;
  final List<SharedBatch> sharedBatches;

  StudentProfile({
    required this.id,
    required this.name,
    required this.erpId,
    required this.phone,
    required this.location,
    required this.dateOfBirth,
    required this.standard,
    this.profileImageUrl,
    required this.sharedBatches,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> j) {
    final rawDob = j['date_of_birth'] as String? ?? '';
    String dob = '';
    try {
      final dt = DateTime.parse(rawDob);
      dob = '${_ordinal(dt.day)} ${_monthName(dt.month)} ${dt.year}';
    } catch (_) {
      dob = rawDob;
    }

    final rawImg = j['profile_image'] as String?;
    String? imgUrl;
    if (rawImg != null && rawImg.isNotEmpty) {
      imgUrl = rawImg.startsWith('http')
          ? rawImg
          : '${ApiConstants.fileBaseUrl}$rawImg';
    }

    final batches = (j['shared_batches'] as List? ?? [])
        .map((b) => SharedBatch.fromJson(b as Map<String, dynamic>))
        .toList();

    return StudentProfile(
      id:              j['id'] as int? ?? 0,
      name:            j['name'] as String? ?? '',
      erpId:           j['erp_id'] as String? ?? '',
      phone:           j['phone_number'] as String? ?? '',
      location:        j['location'] as String? ?? '',
      dateOfBirth:     dob,
      standard:        j['standard'] as String? ?? '',
      profileImageUrl: imgUrl,
      sharedBatches:   batches,
    );
  }

  static String _ordinal(int d) {
    if (d >= 11 && d <= 13) return '${d}th';
    switch (d % 10) {
      case 1: return '${d}st';
      case 2: return '${d}nd';
      case 3: return '${d}rd';
      default: return '${d}th';
    }
  }

  static String _monthName(int m) => const [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ][m];
}

// ─── CONTROLLER ───────────────────────────────────────────────────────────────

class ContactInfoController extends GetxController {

  final ChatModel chat;
  ContactInfoController(this.chat);

  // ── State ──────────────────────────────────────────────────────────────────
  bool isLoading     = true;
  bool isDownloading = false;
  StudentProfile? profile;
  String? errorMsg;

  // Shared batches for the student view (populated via getStudentBatches)
  List<SharedBatch> studentSharedBatches = [];

  // Save-to-photos path: null = default gallery
  String? saveToPhotosPath;
  static const String _savePathKey = 'contact_info_save_path';

  // GlobalKey used to capture the card widget as a PNG
  final cardKey = GlobalKey();

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isGroup => chat.isGroup;

  String get currentRole =>
      Get.find<SharedPreferences>().getString(StorageConstants.role) ?? '';

  /// "about" text — empty string if nothing to show
  String get displayAbout => chat.about ?? '';

  /// Subtitle under name — member count for groups, empty for private
  String get memberSubtitle =>
      isGroup ? '${chat.memberCount ?? 0} members' : '';

  String get saveToPhotosLabel =>
      saveToPhotosPath == null ? 'Default' : _shortPath(saveToPhotosPath!);

  String _shortPath(String p) {
    final parts = p.split('/');
    return parts.length > 1 ? parts.last : p;
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _loadSavePath();
    if (!isGroup) {
      if (currentRole == 'teacher') {
        _loadProfile();
      } else {
        // Student viewing a teacher — load shared batches only
        _loadStudentSharedBatches();
      }
    } else {
      isLoading = false;
    }
  }

  // ── Data loading ──────────────────────────────────────────────────────────

  Future<void> _loadSavePath() async {
    final prefs = Get.find<SharedPreferences>();
    saveToPhotosPath = prefs.getString(_savePathKey);
    update();
  }

  Future<void> _loadProfile() async {
    final rawId = chat.id.startsWith('p_') || chat.id.startsWith('b_')
        ? chat.id.substring(2)
        : chat.id;
    final studentId = int.tryParse(rawId);
    if (studentId == null) {
      errorMsg = 'Invalid student ID';
      isLoading = false;
      update();
      return;
    }

    try {
      final res = await Get.find<StudentRepo>().getStudentById(studentId);
      final body = res.body;
      if (res.statusCode == 200 &&
          body is Map<String, dynamic> &&
          body['success'] == true) {
        profile = StudentProfile.fromJson(body['data'] as Map<String, dynamic>);
      } else {
        errorMsg = 'Could not load profile';
        log('ContactInfo error: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      errorMsg = 'Could not load profile';
      log('ContactInfo exception: $e');
    }

    isLoading = false;
    update();
  }

  /// Student role: fetch all the student's batches and filter to ones
  /// that contain the teacher they're viewing (chat.id = teacher id).
  Future<void> _loadStudentSharedBatches() async {
    final teacherId = int.tryParse(
      chat.id.startsWith('p_') || chat.id.startsWith('b_')
          ? chat.id.substring(2)
          : chat.id,
    );

    if (teacherId == null) {
      isLoading = false;
      update();
      return;
    }

    try {
      final res = await Get.find<StudentRepo>().getStudentBatches();
      final body = res.body;
      if (res.statusCode == 200 &&
          body is Map<String, dynamic> &&
          body['success'] == true) {
        final batches = body['batches'] as List? ?? [];
        // Keep only batches where this teacher is present
        studentSharedBatches = batches
            .where((b) {
          final teachers = (b['Teachers'] as List? ?? []);
          return teachers.any((t) => t['id'] == teacherId);
        })
            .map((b) => SharedBatch(
          id:   (b['id'] as num).toInt(),
          name: b['name'] as String? ?? '',
        ))
            .toList();
      }
    } catch (e) {
      log('_loadStudentSharedBatches error: $e');
    }

    isLoading = false;
    update();
  }

  // ── Save to photos path picker ────────────────────────────────────────────

  Future<void> pickSavePath() async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose folder to save photos',
    );
    if (result == null) return; // user cancelled

    saveToPhotosPath = result;
    await Get.find<SharedPreferences>().setString(_savePathKey, result);
    update();
    AppToast.show('Save location updated');
  }

  void resetSavePath() async {
    saveToPhotosPath = null;
    await Get.find<SharedPreferences>().remove(_savePathKey);
    update();
    AppToast.show('Save location reset to default gallery');
  }

  // ── Save image to photos (used from chat image bubbles via this setting) ───

  /// Saves [imageUrl] to the user-chosen path or default gallery.
  Future<void> saveImageToPhotos(String imageUrl) async {
    try {
      // Download to temp
      final resp = await http.get(Uri.parse(imageUrl));
      final fileName = imageUrl.split('/').last.split('?').first;

      if (saveToPhotosPath != null) {
        // Save to custom folder
        final file = File('$saveToPhotosPath/$fileName');
        await file.writeAsBytes(resp.bodyBytes);
        AppToast.show('Saved to $saveToPhotosPath',
            backgroundColor: Colors.green.shade700);
      } else {
        // Save to default gallery
        final dir  = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(resp.bodyBytes);
        await Gal.putImage(file.path);
        AppToast.show('Saved to gallery',
            backgroundColor: Colors.green.shade700);
      }
    } catch (e) {
      log('saveImageToPhotos error: $e');
      AppToast.show('Failed to save image');
    }
  }

  // ── Download card (teacher only) ─────────────────────────────────────────

  Future<void> downloadCard() async {
    if (isDownloading) return;
    isDownloading = true;
    update();

    try {
      final boundary = cardKey.currentContext?.findRenderObject()
      as RenderRepaintBoundary?;
      if (boundary == null) {
        AppToast.show('Card not ready, please try again');
        return;
      }

      final image    = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Failed to encode image');

      final pngBytes = byteData.buffer.asUint8List();
      final fileName = 'student_${profile?.erpId ?? 'card'}.png';

      if (saveToPhotosPath != null) {
        final file = File('$saveToPhotosPath/$fileName');
        await file.writeAsBytes(pngBytes);
        AppToast.show('Card saved to $saveToPhotosPath',
            backgroundColor: Colors.green.shade700);
      } else {
        final dir  = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(pngBytes);
        await Gal.putImage(file.path);
        AppToast.show('Card saved to gallery',
            backgroundColor: Colors.green.shade700);
      }
    } catch (e) {
      log('downloadCard error: $e');
      AppToast.show('Failed to save card');
    } finally {
      isDownloading = false;
      update();
    }
  }

  // ── Report ────────────────────────────────────────────────────────────────

  Future<void> reportContact({String? reason}) async {
    final rawId = chat.id.startsWith('p_') || chat.id.startsWith('b_')
        ? chat.id.substring(2)
        : chat.id;
    final reportedId = int.tryParse(rawId);
    if (reportedId == null) return;

    // The reported user's role is opposite to the reporter's role
    final reportedRole = currentRole == 'teacher' ? 'student' : 'teacher';

    try {
      final res = await Get.find<ChatRepo>().submitReport(
        reportedId:   reportedId,
        reportedRole: reportedRole,
        reason:       reason,
      );
      final body = res.body;
      if (res.statusCode == 200 &&
          body is Map<String, dynamic> &&
          body['success'] == true) {
        AppToast.show('Report submitted successfully',
            backgroundColor: Colors.green.shade700);
      } else {
        AppToast.show('Failed to submit report');
      }
    } catch (e) {
      log('reportContact error: $e');
      AppToast.show('Failed to submit report');
    }
  }
}