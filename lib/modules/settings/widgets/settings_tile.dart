import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';

class SettingsTile extends StatelessWidget {
  final IconData     icon;
  final String       title;
  final VoidCallback onTap;
  final Color?       iconColor;
  final Color?       titleColor;
  final Widget?      trailing;
  final bool         showChevron;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.titleColor,
    this.trailing,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.chatPrimary.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: iconColor ?? AppColors.grey, size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 15,
                    color: titleColor ?? AppColors.white,
                  ),
                ),
              ),
              if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
              if (showChevron)
                const Icon(Icons.chevron_right,
                    color: AppColors.grey, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}