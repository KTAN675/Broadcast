import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constant/app_colors.dart';
import '../../constant/app_textstyle.dart';
import '../../routes/app_routes.dart';
import '../updates/updates_controller.dart';
import '../updates/widgets/batch_tile.dart';
import 'communities_controller.dart';
import 'navigation/communities_navigator.dart';
import 'widgets/communities_header.dart';

class CommunitiesView extends StatelessWidget {
  const CommunitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<UpdatesController>(
          builder: (updatesCtrl) {

            // First ever load — no cache yet, show spinner
            if (updatesCtrl.isLoading && updatesCtrl.batches.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.chatPrimary),
              );
            }

            return RefreshIndicator(
              color: AppColors.chatPrimary,
              backgroundColor: const Color(0xFF1E1E1E),
              onRefresh: () => Get.find<CommunitiesController>().refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [

                  const SizedBox(height: 20),

                  // ── Page heading ────────────────────────────────────────
                  Text("Communities", style: AppTextStyles.headingLarge),

                  const SizedBox(height: 4),

                  // Role-aware subtitle line under the heading
                  Text(
                    updatesCtrl.isStudent
                        ? "Your enrolled batches"
                        : "${updatesCtrl.totalBatches} "
                        "batch${updatesCtrl.totalBatches == 1 ? '' : 'es'}"
                        " · ${updatesCtrl.totalStudents} "
                        "student${updatesCtrl.totalStudents == 1 ? '' : 's'}",
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.grey,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const CommunitiesHeader(),

                  const SizedBox(height: 16),

                  // ── Offline banner ──────────────────────────────────────
                  if (updatesCtrl.isOffline)
                    _OfflineBanner(
                      onRetry: () =>
                          Get.find<CommunitiesController>().refresh(),
                    ),

                  if (updatesCtrl.isOffline) const SizedBox(height: 12),

                  // ── Batch list ──────────────────────────────────────────
                  if (updatesCtrl.batches.isEmpty && !updatesCtrl.isLoading)
                    _EmptyState(isOffline: updatesCtrl.isOffline)
                  else
                    ...updatesCtrl.batches.map((batch) {
                      // Teacher: show student count  e.g. "24 students"
                      // Student: show teacher names  e.g. "Mr. Singh"
                      final subtitle = updatesCtrl.isStudent
                          ? (batch.teacherNames.isNotEmpty
                          ? batch.teacherNames
                          : "No teachers assigned")
                          : "${batch.studentCount} "
                          "student${batch.studentCount == 1 ? '' : 's'}";

                      return BatchTile(
                        title:    batch.name,
                        subtitle: subtitle,
                        onTap: () {
                          CommunitiesNavigator.navigatorKey.currentState
                              ?.pushNamed(
                            AppRoutes.batchDetail,
                            arguments: batch,
                          );
                        },
                      );
                    }),

                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── OFFLINE BANNER ───────────────────────────────────────────────────────────

class _OfflineBanner extends StatelessWidget {
  final VoidCallback onRetry;
  const _OfflineBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF3A1A1A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: Colors.redAccent, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Showing cached data — you're offline",
              style: AppTextStyles.caption
                  .copyWith(fontSize: 12, color: Colors.redAccent),
            ),
          ),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Retry",
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11,
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── EMPTY STATE ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool isOffline;
  const _EmptyState({required this.isOffline});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            Icon(
              isOffline ? Icons.wifi_off_rounded : Icons.group_outlined,
              color: AppColors.grey,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              isOffline ? "No cached data available" : "No communities yet",
              style: AppTextStyles.body.copyWith(color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }
}