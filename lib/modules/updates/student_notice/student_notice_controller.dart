import 'dart:developer';
import 'package:flutter/material.dart';

import '../../../data/models/notice_model.dart';
import '../../../data/repositories/reminder_repo.dart';

class StudentNoticeController {
  final ReminderRepo repo;

  StudentNoticeController({required this.repo});

  List<NoticeModel> notices = [];
  bool isLoading = false;

  // Called by StatefulWidget — pass setState so we can trigger rebuilds
  Future<void> fetchNotices(VoidCallback setState) async {
    isLoading = true;
    setState();

    try {
      final response = await repo.getNotices();

      if (response.statusCode == 200 &&
          response.body["success"] == true) {
        final List data = response.body["notices"] ?? [];
        notices = data.map((e) => NoticeModel.fromJson(e)).toList();
        notices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      log("Student notice error: $e");
    }

    isLoading = false;
    setState();
  }

  void showFilterOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _filterItem(context, "Recent"),
            _filterItem(context, "This Week"),
            _filterItem(context, "This Month"),
            _filterItem(context, "This Year"),
            _filterItem(context, "Calendar"),
          ],
        ),
      ),
    );
  }

  Widget _filterItem(BuildContext context, String title) {
    return ListTile(
      title: Text(title),
      onTap: () => Navigator.of(context).pop(),
    );
  }
}