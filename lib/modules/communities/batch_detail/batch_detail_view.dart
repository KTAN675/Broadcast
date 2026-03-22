import 'package:flutter/material.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import 'package:get/get.dart';
import '../../../modules/main_shell/main_shell_controller.dart';
import 'batch_detail_controller.dart';
import 'widgets/batch_student_tile.dart';
import 'widgets/batch_teacher_tile.dart';
import 'widgets/batch_search_bar.dart';
import 'widgets/batch_offline_banner.dart';

/// Uses AnimatedBuilder directly on the controller so there is
/// no GetBuilder(init:) double-onInit issue and no tag conflicts.
class BatchDetailView extends StatelessWidget {
  final BatchDetailController controller;
  const BatchDetailView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Header + search ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.arrow_back_ios,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          controller.batch.name,
                          style: AppTextStyles.headingMedium.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  // Search bar only shown for teachers (searching students).
                  // Students see a short list of teachers — no search needed.
                  if (!controller.isStudent) ...[
                    const SizedBox(height: 16),
                    BatchSearchBar(
                      onChanged: controller.onSearch,
                      onClear: controller.clearSearch,
                    ),
                  ],
                ],
              ),
            ),

            // ── Reactive list ──────────────────────────────────────────────
            Expanded(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final ctrl = controller;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ctrl.isStudent)
                              Text(
                                "${ctrl.teachers.length} "
                                    "teacher${ctrl.teachers.length == 1 ? '' : 's'}",
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.grey),
                              )
                            else
                              Text(
                                "${ctrl.students.length} "
                                    "student${ctrl.students.length == 1 ? '' : 's'}"
                                    "${ctrl.isSearching ? ' found' : ''}",
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.grey),
                              ),
                            if (ctrl.isOffline) ...[
                              const SizedBox(height: 10),
                              BatchOfflineBanner(onRetry: ctrl.refresh),
                            ],
                          ],
                        ),
                      ),
                      Expanded(child: _buildBody(ctrl)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BatchDetailController ctrl) {
    if (ctrl.isLoading && ctrl.students.isEmpty && ctrl.teachers.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.chatPrimary),
      );
    }

    if (ctrl.errorMessage != null &&
        ctrl.students.isEmpty &&
        ctrl.teachers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ctrl.errorMessage!,
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: ctrl.refresh,
              child: const Text("Retry",
                  style: TextStyle(color: AppColors.chatPrimary)),
            ),
          ],
        ),
      );
    }

    // ── Student view: list of teachers ────────────────────────────────────
    if (ctrl.isStudent) {
      if (ctrl.teachers.isEmpty) {
        return Center(
          child: Text("No teachers in this batch",
              style: AppTextStyles.body.copyWith(color: AppColors.grey)),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
        itemCount: ctrl.teachers.length,
        itemBuilder: (_, i) => BatchTeacherTile(
          teacher: ctrl.teachers[i],
          onTap: () {
            if (Get.isRegistered<MainShellController>()) {
              Get.find<MainShellController>().openTeacherChat(ctrl.teachers[i]);
            }
          },
        ),
      );
    }

    // ── Teacher view: list of students ─────────────────────────────────────
    if (ctrl.students.isEmpty && ctrl.isSearching) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, color: AppColors.grey, size: 48),
            const SizedBox(height: 12),
            Text(
              'No students match "${ctrl.searchQuery}"',
              style: AppTextStyles.body.copyWith(color: AppColors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (ctrl.students.isEmpty) {
      return Center(
        child: Text("No students in this batch",
            style: AppTextStyles.body.copyWith(color: AppColors.grey)),
      );
    }

    final items = List.unmodifiable(ctrl.students);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
      itemCount: items.length,
      itemBuilder: (_, i) => BatchStudentTile(
        name:         items[i].name,
        profileImage: items[i].profileImage,
        erpId:        items[i].erpId,
        standard:     items[i].standard,
        onTap: () {
          if (Get.isRegistered<MainShellController>()) {
            Get.find<MainShellController>().openStudentChat(items[i]);
          }
        },
      ),
    );
  }
}

// /// Uses AnimatedBuilder directly on the controller so there is
// /// no GetBuilder(init:) double-onInit issue and no tag conflicts.
// class BatchDetailView extends StatelessWidget {
//   final BatchDetailController controller;
//   const BatchDetailView({super.key, required this.controller});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Column(
//           children: [
//
//             // ── Header + search — never rebuilt ───────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       GestureDetector(
//                         onTap: () => Navigator.of(context).pop(),
//                         child: const Icon(Icons.arrow_back_ios,
//                             color: Colors.white, size: 20),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           controller.batch.name,
//                           style: AppTextStyles.headingMedium.copyWith(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   // Outside AnimatedBuilder — never reset on update()
//                   BatchSearchBar(
//                     onChanged: controller.onSearch,
//                     onClear: controller.clearSearch,
//                   ),
//                 ],
//               ),
//             ),
//
//             // ── Reactive list — listens to controller ─────────────────────
//             Expanded(
//               child: AnimatedBuilder(
//                 animation: controller,
//                 builder: (context, _) {
//                   final ctrl = controller;
//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "${ctrl.students.length} "
//                                   "student${ctrl.students.length == 1 ? '' : 's'}"
//                                   "${ctrl.isSearching ? ' found' : ''}",
//                               style: AppTextStyles.caption
//                                   .copyWith(color: AppColors.grey),
//                             ),
//                             if (ctrl.isOffline) ...[
//                               const SizedBox(height: 10),
//                               BatchOfflineBanner(onRetry: ctrl.refresh),
//                             ],
//                           ],
//                         ),
//                       ),
//                       Expanded(child: _buildBody(ctrl)),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBody(BatchDetailController ctrl) {
//     if (ctrl.isLoading && ctrl.students.isEmpty) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.chatPrimary),
//       );
//     }
//
//     if (ctrl.errorMessage != null && ctrl.students.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(ctrl.errorMessage!,
//                 style: const TextStyle(color: Colors.grey)),
//             const SizedBox(height: 12),
//             TextButton(
//               onPressed: ctrl.refresh,
//               child: const Text("Retry",
//                   style: TextStyle(color: AppColors.chatPrimary)),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (ctrl.students.isEmpty && ctrl.isSearching) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.search_off, color: AppColors.grey, size: 48),
//             const SizedBox(height: 12),
//             Text(
//               'No students match "${ctrl.searchQuery}"',
//               style: AppTextStyles.body.copyWith(color: AppColors.grey),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (ctrl.students.isEmpty) {
//       return Center(
//         child: Text("No students in this batch",
//             style: AppTextStyles.body.copyWith(color: AppColors.grey)),
//       );
//     }
//
//     final items = List.unmodifiable(ctrl.students);
//     return ListView.builder(
//       padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
//       itemCount: items.length,
//       itemBuilder: (_, i) => BatchStudentTile(
//         name: items[i].name,
//         profileImage: items[i].profileImage,
//         erpId: items[i].erpId,
//         standard: items[i].standard,
//         onTap: () {
//           if (Get.isRegistered<MainShellController>()) {
//             Get.find<MainShellController>().openStudentChat(items[i]);
//           }
//         },
//       ),
//     );
//   }
// }