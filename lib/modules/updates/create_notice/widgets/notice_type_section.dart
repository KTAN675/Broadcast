import 'package:broadcast/modules/updates/create_notice/widgets/student_selector.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../constant/app_colors.dart';
import '../create_notice_controller.dart';
import 'notice_type_selector.dart';
import 'batch_dropdown.dart';

class NoticeTypeSection extends GetView<CreateNoticeController> {
  const NoticeTypeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CreateNoticeController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Select Type",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            // ─── INDIVIDUAL STUDENT ───────────────────────────────────────
            NoticeTypeSelector(
              title: "Individual Student",
              expandable: true,
              selected: controller.selectedType == "individual",
              onTap: () => controller.selectType("individual"),
            ),

            if (controller.selectedType == "individual") ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppColors.background,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => StudentPickerDialog(
                      students: controller.students,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: controller.selectedStudentIds.isEmpty
                          ? Colors.redAccent.withValues(alpha: 0.6)
                          : AppColors.chatPrimary.withValues(alpha: 0.4), // was Colors.white24
                    ),
                    color: AppColors.lightGrey, // was Color(0xFF1E1E1E)
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        controller.selectedStudentIds.isEmpty
                            ? "Select Students"
                            : "${controller.selectedStudentIds.length} student${controller.selectedStudentIds.length == 1 ? '' : 's'} selected",
                        style: TextStyle(
                          color: controller.selectedStudentIds.isEmpty
                              ? AppColors.grey  // was Colors.white54
                              : Colors.white,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.chatPrimary), // was Colors.white
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),

            // ─── SELECTED BATCH ───────────────────────────────────────────
            NoticeTypeSelector(
              title: "Selected Batch",
              expandable: true,
              selected: controller.selectedType == "batch",
              onTap: () => controller.selectType("batch"),
            ),

            if (controller.selectedType == "batch") ...[
              const SizedBox(height: 10),
              SingleBatchDropdown(
                selectedBatch: controller.selectedBatch,
                batches: controller.batchList,
                onChanged: controller.changeBatch,
              ),
            ],

            const SizedBox(height: 8),

            // ─── MULTIPLE BATCHES ─────────────────────────────────────────
            NoticeTypeSelector(
              title: "Multiple Batches",
              expandable: true,
              selected: controller.selectedType == "multiple",
              onTap: () => controller.selectType("multiple"),
            ),

            if (controller.selectedType == "multiple") ...[
              const SizedBox(height: 10),
              if (controller.selectedBatchIds.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    "Select at least one batch",
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              MultiBatchSelector(
                batches: controller.batchList,
                selectedBatchIds: controller.selectedBatchIds,
                onToggle: controller.toggleBatch,
              ),
            ],

            const SizedBox(height: 8),

            // ─── WHOLE INSTITUTE ──────────────────────────────────────────
            NoticeTypeSelector(
              title: "Whole Institute",
              selected: controller.selectedType == "institute",
              onTap: () => controller.selectType("institute"),
            ),
          ],
        );
      },
    );
  }
}