import 'package:flutter/material.dart';
import '../../../../../constant/app_colors.dart';
import '../../../../../constant/app_textstyle.dart';

class ReactionRow extends StatelessWidget {
  final List<String> reactions;
  final bool isMine;
  final Function(String emoji)? onTap;

  const ReactionRow({
    super.key,
    required this.reactions,
    required this.isMine,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (reactions.isEmpty) return const SizedBox.shrink();

    // Count each emoji
    final Map<String, int> counts = {};
    for (final e in reactions) {
      counts[e] = (counts[e] ?? 0) + 1;
    }

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(
          top: 4,
          left: isMine ? 0 : 8,
          right: isMine ? 8 : 0,
        ),
        child: Wrap(
          spacing: 4,
          children: counts.entries.map((entry) {
            return GestureDetector(
              onTap: () => onTap?.call(entry.key),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.chatPrimary.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(fontSize: 13),
                    ),
                    if (entry.value > 1) ...[
                      const SizedBox(width: 3),
                      Text(
                        entry.value.toString(),
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}