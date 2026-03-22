import 'package:broadcast/modules/updates/reminders/widgets/reminder_detail_dialog.dart';
import 'package:flutter/material.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../utils/date_format.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../../../routes/app_routes.dart';
import '../navigation/updates_navigator.dart';
import '../widgets/notice_card.dart';
import '../../../data/models/notice_model.dart';
import 'reminders_controller.dart';

class RemindersView extends StatelessWidget {
  final RemindersController controller;
  const RemindersView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => UpdatesNavigator.navigatorKey.currentState?.pop(),
        ),
        title: Text("Reminders", style: AppTextStyles.headingMedium),
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [

                const SizedBox(height: 20),

                // Loading
                if (controller.isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.chatPrimary,
                      ),
                    ),
                  )

                // Empty
                else if (controller.reminders.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            "assets/images/empty_notices.png",
                            height: 120,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "No reminders found",
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )

                // List
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: controller.reminders.length,
                      itemBuilder: (context, index) {
                        final NoticeModel reminder =
                        controller.reminders[index];
                        return GestureDetector(
                          onTap: () =>
                              _showReminderDialog(context, reminder),
                          child: NoticeCard(
                            title: reminder.title,
                            subtitle: formatTargetType(reminder.targetType),
                            dateTime:
                            reminder.expiryDate ?? reminder.createdAt,
                            tag: reminder.highPriority
                                ? "High Priority"
                                : "Notice",
                            showMenu: true,
                            onSendReminder: controller.isSending
                                ? null
                                : () =>
                                controller.sendReminder(reminder.id),
                          ),
                        );
                      },
                    ),
                  ),

                AppPrimaryButton(
                  title: "Add New Notice",
                  onTap: () => UpdatesNavigator.navigatorKey.currentState
                      ?.pushNamed(AppRoutes.createNotice),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showReminderDialog(BuildContext context, NoticeModel reminder) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => ReminderDetailDialog(
        title: reminder.title,
        message: reminder.body,
      ),
    );
  }
}