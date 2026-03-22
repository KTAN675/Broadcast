import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../data/models/batch_model.dart';
import '../../../data/models/student_model.dart';
import '../../../data/repositories/batch_repo.dart';
import '../../../data/repositories/student_repo.dart';
import '../../../data/repositories/notice_repo.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/app_toast.dart';
import '../navigation/updates_navigator.dart';
import '../updates_controller.dart';

class CreateNoticeController extends GetxController {

  final BatchRepo   batchRepo   = Get.find();
  final StudentRepo studentRepo = Get.find();
  final NoticeRepo  noticeRepo  = Get.find();

  final titleController   = TextEditingController();
  final messageController = TextEditingController();
  final dateController    = TextEditingController();
  final timeController    = TextEditingController();

  bool highPriority = false;
  bool pinMessage   = false;

  String selectedType = "individual";

  DateTime?  selectedDate;
  TimeOfDay? selectedTime;

  List<BatchModel>   batchList = [];
  List<StudentModel> students  = [];

  BatchModel? selectedBatch;

  List<int> selectedBatchIds   = [];
  List<int> selectedStudentIds = [];

  bool isLoading = false;

  String sentToLabel = "";

  @override
  void onInit() {
    super.onInit();
    fetchBatches();
    fetchStudents();
  }

  // ─── FETCH ────────────────────────────────────────────────────────────────

  Future<void> fetchBatches() async {
    final response = await batchRepo.getTeacherBatches();
    if (response.statusCode == 200 && response.body["success"] == true) {
      batchList = (response.body["batches"] as List)
          .map((e) => BatchModel.fromJson(e))
          .toList();
      if (batchList.isNotEmpty) selectedBatch = batchList.first;
      if (!isClosed) update();
    }
  }

  Future<void> fetchStudents() async {
    final response = await studentRepo.getStudents();
    if (response.statusCode == 200 && response.body["success"] == true) {
      students = (response.body["students"] as List)
          .map((e) => StudentModel.fromJson(e))
          .toList();
      if (!isClosed) update();
    } else {
      log("Student API failed: ${response.body}");
    }
  }

  // ─── TOGGLES ──────────────────────────────────────────────────────────────

  void togglePriority(bool value) { highPriority = value; update(); }
  void togglePin(bool value)      { pinMessage   = value; update(); }

  void selectType(String type) { selectedType = type; update(); }

  void changeBatch(BatchModel batch) { selectedBatch = batch; update(); }

  void toggleBatch(int id) {
    selectedBatchIds.contains(id)
        ? selectedBatchIds.remove(id)
        : selectedBatchIds.add(id);
    update();
  }

  void toggleStudent(int id) {
    selectedStudentIds.contains(id)
        ? selectedStudentIds.remove(id)
        : selectedStudentIds.add(id);
    update();
  }

  // ─── DATE / TIME ──────────────────────────────────────────────────────────

  // Shared ColorScheme used by both pickers — dark background, gold accents.
  static ColorScheme get _pickerColorScheme => const ColorScheme.dark(
    primary:    AppColors.chatPrimary,   // selected day / clock hand / OK button
    onPrimary:  Colors.black,            // text ON the gold selection
    surface:    AppColors.lightGrey,     // dialog/header background
    onSurface:  Colors.white,            // unselected day numbers / labels
    secondary:  AppColors.chatPrimary,
    onSecondary: Colors.black,
  );

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context:     context,
      firstDate:   DateTime.now(),
      lastDate:    DateTime(2100),
      initialDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:     _pickerColorScheme,
          dialogTheme: const DialogThemeData(
            backgroundColor: AppColors.lightGrey,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      selectedDate = picked;
      dateController.text =
      "${picked.day.toString().padLeft(2, '0')}-"
          "${picked.month.toString().padLeft(2, '0')}-"
          "${picked.year}";
      update();
    }
  }

  Future<void> pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context:     context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:     _pickerColorScheme,
          dialogTheme: const DialogThemeData(
            backgroundColor: AppColors.lightGrey,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      selectedTime = picked;
      timeController.text = picked.format(context);
      update();
    }
  }

  // ─── VALIDATION ───────────────────────────────────────────────────────────

  bool _validate() {
    if (titleController.text.trim().isEmpty) {
      AppToast.show("Enter a notice title");
      return false;
    }

    if (messageController.text.trim().isEmpty) {
      AppToast.show("Enter a notice message");
      return false;
    }

    if (selectedDate == null) {
      AppToast.show("Select an expiry date");
      return false;
    }

    if (selectedTime == null) {
      AppToast.show("Select an expiry time");
      return false;
    }

    if (selectedType == "individual" && selectedStudentIds.isEmpty) {
      AppToast.show("Select at least one student");
      return false;
    }

    if (selectedType == "batch" && selectedBatch == null) {
      AppToast.show("Select a batch");
      return false;
    }

    if (selectedType == "multiple" && selectedBatchIds.isEmpty) {
      AppToast.show("Select at least one batch");
      return false;
    }

    return true;
  }

  // ─── SEND ─────────────────────────────────────────────────────────────────

  Future<void> sendNotice() async {
    if (!_validate()) return;

    isLoading = true;
    update();

    final expiry = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    ).toIso8601String();

    final Map<String, dynamic> body = {
      "title":         titleController.text.trim(),
      "body":          messageController.text.trim(),
      "pin_message":   pinMessage,
      "high_priority": highPriority,
      "expiry_date":   expiry,
    };

    if (selectedType == "individual") {
      body["target_type"]  = "student";
      body["student_ids"]  = selectedStudentIds;
      final count = selectedStudentIds.length;
      sentToLabel = "$count student${count == 1 ? '' : 's'}";

    } else if (selectedType == "batch") {
      body["target_type"] = "batch";
      body["batch_ids"]   = [selectedBatch!.id];
      sentToLabel = selectedBatch!.name;

    } else if (selectedType == "multiple") {
      body["target_type"] = "multiple_batches";
      body["batch_ids"]   = selectedBatchIds;
      final names = batchList
          .where((b) => selectedBatchIds.contains(b.id))
          .map((b) => b.name)
          .join(", ");
      sentToLabel = names.isEmpty ? "selected batches" : names;

    } else if (selectedType == "institute") {
      body["target_type"] = "institute";
      sentToLabel = "entire institute";
    }

    log("Sending notice body: $body");

    final response = await noticeRepo.createNotice(body);

    isLoading = false;
    if (!isClosed) update();

    if (response.statusCode == 200 && response.body["success"] == true) {

      if (Get.isRegistered<UpdatesController>()) {
        Get.find<UpdatesController>().fetchNotices();
      }

      UpdatesNavigator.navigatorKey.currentState
          ?.pushNamed(AppRoutes.reminderSent, arguments: sentToLabel);

    } else {
      final msg = response.body?["message"]?.toString() ?? "Failed to send notice";
      AppToast.show(msg);
    }
  }

  // ─── CLEANUP ──────────────────────────────────────────────────────────────

  @override
  void onClose() {
    titleController.dispose();
    messageController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.onClose();
  }
}