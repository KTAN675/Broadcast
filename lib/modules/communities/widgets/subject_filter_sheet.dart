import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../communities_controller.dart';

class SubjectFilterSheet extends StatelessWidget {
  const SubjectFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {

    return GetBuilder<CommunitiesController>(
      builder: (controller) {

        return Container(
          padding: const EdgeInsets.all(20),

          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// TITLE
              Text(
                "Subjects",
                style: AppTextStyles.headingMedium.copyWith(
                  color: AppColors.chatPrimary,
                ),
              ),

              const SizedBox(height: 16),

              const Divider(color: AppColors.chatPrimary),

              const SizedBox(height: 12),

              /// SUBJECT LIST
              ...controller.subjects.map((subject) {

                final selected =
                controller.selectedSubjects.contains(subject);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      Text(
                        subject,
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.chatPrimary,
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          controller.toggleSubject(subject);
                        },

                        child: Container(
                          height: 26,
                          width: 26,

                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.chatPrimary
                                : Colors.transparent,

                            borderRadius: BorderRadius.circular(6),

                            border: Border.all(
                              color: AppColors.chatPrimary,
                              width: 2,
                            ),
                          ),

                          child: selected
                              ? const Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.black,
                          )
                              : null,
                        ),
                      )
                    ],
                  ),
                );
              }),

              const SizedBox(height: 24),

              /// BUTTONS
              Row(
                children: [

                  /// CLEAR ALL (SECONDARY BUTTON)
                  Expanded(
                    child: InkWell(
                      onTap: controller.clearFilter,

                      child: Container(
                        height: 58,

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.chatPrimary,
                          ),
                        ),

                        alignment: Alignment.center,

                        child: Text(
                          "Clear All",
                          style: AppTextStyles.title.copyWith(
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// DONE (PRIMARY BUTTON)
                  Expanded(
                    child: AppPrimaryButton(
                      title: "Done",
                      onTap: controller.applyFilter,
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}