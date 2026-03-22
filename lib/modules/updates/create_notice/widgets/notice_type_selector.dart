import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class NoticeTypeSelector extends StatelessWidget {
  final String title;
  final bool selected;
  final bool expandable;
  final VoidCallback onTap;

  const NoticeTypeSelector({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.expandable = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: AppColors.chatPrimary,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),

            if (expandable)
              Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white.withValues(alpha: .7),
              ),
          ],
        ),
      ),
    );
  }
}