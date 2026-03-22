import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as material;

import '../../../../constant/app_colors.dart';
import '../../../../constant/app_gradients.dart';
import '../../../../constant/app_textstyle.dart';

class NoticeCard extends StatelessWidget {

  final String title;
  final String subtitle;

  /// Pass raw DateTime instead of String
  final DateTime dateTime;

  final String tag;

  /// MENU SUPPORT
  final bool showMenu;
  final VoidCallback? onSendReminder;

  const NoticeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.dateTime,
    required this.tag,
    this.showMenu = false,
    this.onSendReminder,
  });

  @override
  Widget build(BuildContext context) {

    final GlobalKey menuKey = GlobalKey();

    final formattedDate = _formatDate(dateTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      child: Column(
        children: [

          /// TOP GRADIENT SECTION

          Container(
            width: double.infinity,

            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 18,
            ),

            decoration: const BoxDecoration(
              gradient: AppGradients.primaryGradient,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(14),
              ),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// TITLE + SUBTITLE

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            title,
                            style: AppTextStyles.title.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            subtitle,
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.black87,
                            ),
                          ),

                        ],
                      ),
                    ),

                    /// DATE + MENU

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [

                        Text(
                          formattedDate,
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.black,
                          ),
                        ),

                        if (showMenu) ...[
                          const SizedBox(height: 4),

                          GestureDetector(
                            key: menuKey,
                            onTap: () {
                              _showMenu(context, menuKey);
                            },
                            child: const Icon(
                              Icons.more_vert,
                              color: Colors.black,
                              size: 20,
                            ),
                          ),
                        ]

                      ],
                    )

                  ],
                ),

              ],
            ),
          ),

          /// BOTTOM TAG STRIP

          Container(
            width: double.infinity,

            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),

            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(14),
              ),
            ),

            child: Row(
              children: [

                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.chatPrimary,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 10),

                Text(
                  tag,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.white,
                  ),
                )

              ],
            ),
          ),

        ],
      ),
    );
  }

  /// DATE FORMATTER

  String _formatDate(DateTime date) {

    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) {
      return "Today ${_time(date)}";
    }

    if (target == tomorrow) {
      return "Tomorrow ${_time(date)}";
    }

    return "${date.day}/${date.month} - ${_time(date)}";
  }

  String _time(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
        ? date.hour - 12
        : date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? "PM" : "AM";
    return "$hour:$minute $period";
  }

  /// POPUP MENU

  void _showMenu(BuildContext context, GlobalKey key) async {

    final RenderBox button =
    key.currentContext!.findRenderObject() as RenderBox;

    final RenderBox overlay =
    Overlay.of(context).context.findRenderObject() as RenderBox;

    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(const Offset(0, 5), ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final result = await material.showMenu(

      context: context,
      position: position,
      color: Colors.white,
      elevation: 6,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),

      items: [

        const PopupMenuItem(
          value: "send_again",
          height: 36,
          padding: EdgeInsets.zero,
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              child: Text(
                "Send Reminder",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),

      ],
    );

    if (result == "send_again") {
      onSendReminder?.call();
    }
  }
}