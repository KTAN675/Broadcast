import 'package:broadcast/modules/updates/reminders/widgets/reminder_detail_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../constant/app_icons.dart';
import '../../../constant/storage_constant.dart';
import '../../../routes/app_routes.dart';
import '../../data/models/batch_model.dart';
import 'navigation/updates_navigator.dart';
import '../main_shell/main_shell_controller.dart'; // ADD THIS
import 'updates_controller.dart';
import 'widgets/stats_card.dart';
import 'widgets/quick_action_card.dart';
import 'widgets/notice_card.dart';
import 'widgets/batch_tile.dart';

class UpdatesView extends StatelessWidget {
  const UpdatesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<UpdatesController>(
          builder: (controller) {

            final isStudent = controller.isStudent;
            final studentName = Get.find<SharedPreferences>()
                .getString(StorageConstants.studentName) ??
                "Student";

            return RefreshIndicator(
              color: AppColors.chatPrimary,
              backgroundColor: AppColors.background,
              onRefresh: () async {
                await controller.fetchBatches();
                await controller.fetchNotices();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 10),

                    /// HEADER
                    if (isStudent)
                      Text("Hi, $studentName",
                          style: AppTextStyles.headingLarge)
                    else
                      Text("Dashboard",
                          style: AppTextStyles.headingLarge),

                    const SizedBox(height: 24),

                    /// TEACHER STATS
                    if (!isStudent) ...[
                      StatsCard(
                        title: "Total Students",
                        value: controller.totalStudents.toString(),
                        icon: AppIcons.students,
                      ),
                      const SizedBox(height: 16),
                      StatsCard(
                        title: "Total Batches",
                        value: controller.totalBatches.toString(),
                        icon: AppIcons.batches,
                      ),
                      const SizedBox(height: 30),
                    ],

                    /// TEACHER ACTIONS
                    if (!isStudent) ...[
                      Text("Quick Actions",
                          style: AppTextStyles.headingMedium),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: QuickActionCard(
                              title: "Send Reminder",
                              icon: AppIcons.reminder,
                              onTap: () => UpdatesNavigator.navigatorKey
                                  .currentState
                                  ?.pushNamed(AppRoutes.reminders),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: QuickActionCard(
                              title: "Create Notice",
                              icon: AppIcons.notice,
                              onTap: () => UpdatesNavigator.navigatorKey
                                  .currentState
                                  ?.pushNamed(AppRoutes.createNotice),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                    ],

                    /// NOTICE BOARD
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Notice Board",
                            style: AppTextStyles.headingMedium),
                        GestureDetector(
                          onTap: () {
                            if (isStudent) {
                              UpdatesNavigator.navigatorKey.currentState
                                  ?.pushNamed(AppRoutes.studentNoticeBoard);
                            } else {
                              UpdatesNavigator.navigatorKey.currentState
                                  ?.pushNamed(AppRoutes.reminders);
                            }
                          },
                          child: Text("View All",
                              style: AppTextStyles.caption),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    if (controller.isNoticeLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.chatPrimary,
                        ),
                      )
                    else if (controller.latestNotices.isEmpty)
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              "assets/images/empty_notices.png",
                              height: 120,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "No notices yet",
                              style: AppTextStyles.caption
                                  .copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    else
                      ...controller.latestNotices.map((notice) =>
                          GestureDetector(
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => ReminderDetailDialog(
                                title: notice.title,
                                message: notice.body,
                              ),
                            ),
                            child: NoticeCard(
                              title: notice.title,
                              subtitle: notice.targetType,
                              dateTime:
                              notice.expiryDate ?? notice.createdAt,
                              tag: notice.highPriority
                                  ? "High Priority"
                                  : "Notice",
                            ),
                          )),

                    const SizedBox(height: 30),

                    /// COMMUNITIES / BATCHES
                    Text(
                      isStudent ? "My Communities" : "Your Batches",
                      style: AppTextStyles.headingMedium,
                    ),

                    const SizedBox(height: 16),

                    if (isStudent)
                      SizedBox(
                        height: 180,
                        child: controller.batches.isEmpty
                            ? _StudentBatchesPlaceholder()
                            : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.batches.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(width: 14),
                          itemBuilder: (_, i) {
                            final batch = controller.batches[i];
                            return _StudentBatchCard(batch: batch);
                          },
                        ),
                      )
                    else if (controller.isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.chatPrimary,
                        ),
                      )
                    else if (controller.batches.isEmpty)
                        _TeacherBatchesPlaceholder(
                          onCreateBatch: () => UpdatesNavigator
                              .navigatorKey.currentState
                              ?.pushNamed(AppRoutes.createNotice),
                        )
                      else
                      // FIX: was pushing batchDetail on UpdatesNavigator.
                      // Now delegates to MainShellController.openBatchGroupChat
                      // which pushes chatDetail on ChatsNavigator (always live
                      // in IndexedStack) then switches to the Chats tab —
                      // same pattern used by CommunitiesView and BatchDetailView.
                        ...controller.batches.map((batch) => BatchTile(
                          title: batch.name,
                          subtitle: "${batch.studentCount} students",
                          onTap: () => Get.find<MainShellController>()
                              .openBatchGroupChat(batch),
                        )),

                    const SizedBox(height: 20),

                    if (isStudent) ...[
                      const SizedBox(height: 30),
                      const _StudentFooter(),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── STUDENT BATCH CARD ───────────────────────────────────────────────────────

class _StudentBatchCard extends StatelessWidget {
  final BatchModel batch;
  const _StudentBatchCard({required this.batch});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // FIX: was pushing batchDetail on UpdatesNavigator.
      // Now delegates to MainShellController.openBatchGroupChat —
      // same pattern used everywhere else in the app.
      onTap: () => Get.find<MainShellController>().openBatchGroupChat(batch),
      child: SizedBox(
        width: 150,
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: batch.profileImage != null
                    ? Image.network(
                  batch.profileImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) => _BatchImageFallback(
                      name: batch.name),
                )
                    : _BatchImageFallback(name: batch.name),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              batch.name,
              style: AppTextStyles.body.copyWith(
                color: Colors.white,
                fontSize: 15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (batch.teacherNames.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                batch.teacherNames,
                style: AppTextStyles.caption.copyWith(fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BatchImageFallback extends StatelessWidget {
  final String name;
  const _BatchImageFallback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.lightGrey,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: AppTextStyles.headingLarge.copyWith(
            color: AppColors.chatPrimary,
            fontSize: 40,
          ),
        ),
      ),
    );
  }
}

// ─── STUDENT FOOTER ───────────────────────────────────────────────────────────

class _StudentFooter extends StatelessWidget {
  const _StudentFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            "assets/images/student_footer.png",
            height: 120,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              "Stay Connected With Your Class",
              style: AppTextStyles.body.copyWith(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── STUDENT BATCHES PLACEHOLDER ─────────────────────────────────────────────

class _StudentBatchesPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.chatPrimary.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 36,
            color: AppColors.chatPrimary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          Text(
            "No batches yet",
            style: AppTextStyles.body.copyWith(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "You'll see your batches here\nonce a teacher adds you",
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              color: AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── TEACHER BATCHES PLACEHOLDER ─────────────────────────────────────────────

class _TeacherBatchesPlaceholder extends StatelessWidget {
  final VoidCallback? onCreateBatch;
  const _TeacherBatchesPlaceholder({this.onCreateBatch});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.chatPrimary.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.chatPrimary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.groups_outlined,
              size: 40,
              color: AppColors.chatPrimary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "No batches yet",
            style: AppTextStyles.title.copyWith(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Your batches will appear here once\nthey are created and assigned to you.",
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              fontSize: 13,
              color: AppColors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}