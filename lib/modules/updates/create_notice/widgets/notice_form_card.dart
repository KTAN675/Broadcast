import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class NoticeSectionCard extends StatelessWidget {

  final Widget child;

  const NoticeSectionCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,                                  // was Color(0xFF111111)
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.chatPrimary.withValues(alpha: 0.18),      // was Colors.white.withValues(alpha: .1)
        ),
      ),
      child: child,
    );
  }
}