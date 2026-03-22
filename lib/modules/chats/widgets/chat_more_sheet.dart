import 'package:flutter/material.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../data/models/chat_model.dart';

class ChatMoreSheet extends StatelessWidget {
  final ChatModel chat;
  final VoidCallback onMarkAsRead;
  final VoidCallback onPin;

  const ChatMoreSheet({
    super.key,
    required this.chat,
    required this.onMarkAsRead,
    required this.onPin,
  });

  @override
  Widget build(BuildContext context) {
    // ── Add future options here as more _Option entries ──
    final options = [
      if (chat.unreadCount > 0)
        _Option(
          icon: Icons.mark_chat_read_outlined,
          label: "Mark as read",
          onTap: () {
            Navigator.pop(context);
            onMarkAsRead();
          },
        ),
      _Option(
        icon: chat.isPinned
            ? Icons.push_pin_outlined
            : Icons.push_pin,
        label: chat.isPinned ? "Unpin" : "Pin",
        onTap: () {
          Navigator.pop(context);
          onPin();
        },
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          /// Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 16),

          /// Chat name header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.background,
                  backgroundImage: chat.avatarUrl != null
                      ? NetworkImage(chat.avatarUrl!)
                      : null,
                  child: chat.avatarUrl == null
                      ? Text(
                    chat.name.isNotEmpty
                        ? chat.name[0].toUpperCase()
                        : '?',
                    style: AppTextStyles.body.copyWith(fontSize: 16),
                  )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    chat.name,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Divider(
            color: AppColors.grey.withValues(alpha: 0.2),
            height: 1,
          ),

          /// Options
          ...options.map(
                (opt) => GestureDetector(
              onTap: opt.onTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(opt.icon, color: AppColors.white, size: 22),
                    const SizedBox(width: 16),
                    Text(
                      opt.label,
                      style: AppTextStyles.body.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Option {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _Option({required this.icon, required this.label, required this.onTap});
}