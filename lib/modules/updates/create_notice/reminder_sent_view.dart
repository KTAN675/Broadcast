import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_icons.dart';
import '../../../constant/app_textstyle.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../../main_shell/main_shell_controller.dart';

class ReminderSentView extends StatelessWidget {
  const ReminderSentView({super.key});

  @override
  Widget build(BuildContext context) {
    final mainShell = Get.find<MainShellController>();

    final sentTo = ModalRoute.of(context)?.settings.arguments as String?
        ?? "your recipients";

    final isInstitute = sentTo == "entire institute";

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Image.asset(AppIcons.reminder2, height: 290),

              Text("Notice Sent!", style: AppTextStyles.headingLarge),

              const SizedBox(height: 8),

              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppTextStyles.body.copyWith(color: AppColors.grey),
                  children: [
                    const TextSpan(text: "Successfully sent to "),
                    TextSpan(
                      text: sentTo,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.chatPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Institute note ──────────────────────────────────────────
              if (isInstitute) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.chatPrimary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.chatPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Your notice has been submitted for review. "
                              "The admin will confirm and broadcast it to the entire institute.",
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.grey,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),

              AppPrimaryButton(
                title: "Back to Home",
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                  mainShell.changeTab(0);
                },
              ),

            ],
          ),
        ),
      ),
    );
  }
}