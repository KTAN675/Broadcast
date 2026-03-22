import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../data/models/notice_model.dart';
import '../../../data/repositories/reminder_repo.dart';
import '../../../utils/date_format.dart';
import '../../updates/widgets/notice_card.dart';
import '../reminders/widgets/reminder_detail_dialog.dart';
import 'student_notice_controller.dart';

class StudentNoticeBoardView extends StatefulWidget {
  const StudentNoticeBoardView({super.key});

  @override
  State<StudentNoticeBoardView> createState() =>
      _StudentNoticeBoardViewState();
}

class _StudentNoticeBoardViewState extends State<StudentNoticeBoardView> {

  late final StudentNoticeController _controller = StudentNoticeController(
    repo: Get.find<ReminderRepo>(),
  );

  @override
  void initState() {
    super.initState();
    // fetch once on open — safe because setState is only called
    // if widget is still mounted
    _controller.fetchNotices(_safeSetState);
  }

  void _safeSetState() {
    if (mounted) setState(() {});
  }

  Future<void> _onRefresh() async {
    await _controller.fetchNotices(_safeSetState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text("Notice Board", style: AppTextStyles.headingMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _controller.showFilterOptions(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.chatPrimary,
        onRefresh: _onRefresh,   // ✅ points to our method, NOT controller directly
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.chatPrimary),
      );
    }

    if (_controller.notices.isEmpty) {
      // must be scrollable for RefreshIndicator to work on empty state
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.4),
          Center(
            child: Text("No notices", style: AppTextStyles.caption),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _controller.notices.length,
      itemBuilder: (context, index) {
        final notice = _controller.notices[index];
        return GestureDetector(
          onTap: () => _showDetail(notice),
          child: NoticeCard(
            title: notice.title,
            subtitle: formatTargetType(notice.targetType),
            dateTime: notice.expiryDate ?? notice.createdAt,
            tag: notice.highPriority ? "High Priority" : "Notice",
            showMenu: false,
          ),
        );
      },
    );
  }

  void _showDetail(NoticeModel notice) {
    showDialog(
      context: context,
      builder: (_) => ReminderDetailDialog(
        title: notice.title,
        message: notice.body,
      ),
    );
  }
}