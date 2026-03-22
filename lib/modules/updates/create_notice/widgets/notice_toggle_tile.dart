import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class NoticeToggleTile extends StatelessWidget {

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const NoticeToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,

      children: [

        Row(
          children: [

            Icon(icon, color: Colors.white),

            const SizedBox(width: 10),

            Text(
              title,
              style: const TextStyle(color: Colors.white),
            )

          ],
        ),

        Switch(
          value: value,
          activeColor: AppColors.chatPrimary,
          onChanged: onChanged,
        )

      ],
    );
  }
}