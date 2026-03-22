import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';
import '../../../../data/models/batch_model.dart';

class BatchTeacherTile extends StatelessWidget {
  final TeacherBrief teacher;
  final VoidCallback? onTap;

  const BatchTeacherTile({
    super.key,
    required this.teacher,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [

            // Avatar — initials only (teacher API has no profile_image)
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.chatPrimary.withValues(alpha: 0.15),
              child: Text(
                teacher.name.isNotEmpty
                    ? teacher.name[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: AppColors.chatPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teacher.name,
                    style: AppTextStyles.title.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Teacher",
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.chatPrimary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // Chat icon
            if (onTap != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.chatPrimary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors.chatPrimary,
                  size: 18,
                ),
              ),

          ],
        ),
      ),
    );
  }
}