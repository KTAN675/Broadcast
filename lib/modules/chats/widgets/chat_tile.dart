import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../data/models/chat_model.dart';
import '../../updates/updates_controller.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;
  final bool isSelected;
  final bool isSelecting;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSwipeMore;

  const ChatTile({
    super.key,
    required this.chat,
    required this.isSelected,
    required this.isSelecting,
    this.onTap,
    this.onLongPress,
    this.onSwipeMore,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(chat.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onSwipeMore?.call();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        color: Colors.grey.shade800,
        child: SizedBox(
          width: 80,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "•••",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "More",
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          color: isSelected
              ? AppColors.chatPrimary.withOpacity(0.12)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [

              /// SELECTION CHECKBOX
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isSelecting
                    ? Padding(
                  key: const ValueKey("checkbox"),
                  padding: const EdgeInsets.only(right: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.chatPrimary
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.chatPrimary
                            : AppColors.grey,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                        size: 14, color: Colors.black)
                        : null,
                  ),
                )
                    : const SizedBox(key: ValueKey("empty")),
              ),

              /// AVATAR
              Stack(
                children: [
                  _buildAvatar(chat),
                  if (chat.isGroup)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: AppColors.chatPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.group,
                            size: 10, color: Colors.black),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 14),

              /// NAME + LAST MESSAGE
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (chat.isPinned)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(
                              Icons.push_pin,
                              size: 13,
                              color: AppColors.chatPrimary,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            chat.name,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _buildLastMessage(chat),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              /// TIME + UNREAD BADGE
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    chat.time,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      color: chat.unreadCount > 0
                          ? AppColors.chatPrimary
                          : AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (chat.unreadCount > 0)
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: AppColors.chatPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          chat.unreadCount > 9
                              ? "9+"
                              : chat.unreadCount.toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 20, height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── AVATAR ─────────────────────────────────────────────────────────────────

  Widget _buildAvatar(ChatModel chat) {
    // For group chats, try to resolve the image from UpdatesController
    // at render time — this handles the race where chats load before batches.
    String? imageUrl = chat.avatarUrl;
    if (chat.isGroup && imageUrl == null) {
      try {
        if (Get.isRegistered<UpdatesController>()) {
          final match = Get.find<UpdatesController>()
              .batches
              .firstWhereOrNull((b) => b.id.toString() == chat.id);
          imageUrl = match?.profileImage;
        }
      } catch (_) {}
    }

    if (imageUrl != null) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.lightGrey,
        backgroundImage: NetworkImage(imageUrl),
      );
    }

    if (chat.isGroup) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.lightGrey,
        child: const Icon(Icons.groups_rounded, size: 28, color: AppColors.grey),
      );
    }

    // Private chat with no photo — themed initial
    return CircleAvatar(
      radius: 28,
      backgroundColor: AppColors.lightGrey,
      child: Text(
        chat.name.isNotEmpty ? chat.name[0].toUpperCase() : '?',
        style: AppTextStyles.title.copyWith(fontSize: 20, color: AppColors.grey),
      ),
    );
  }

  // ── LAST MESSAGE ───────────────────────────────────────────────────────────

  Widget _buildLastMessage(ChatModel chat) {
    final dimColor = chat.unreadCount > 0
        ? AppColors.white.withValues(alpha: 0.7)
        : AppColors.grey;

    final msg = chat.lastMessage;

    // Photo preview
    if (msg == '📷 Photo') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo, size: 15, color: dimColor),
          const SizedBox(width: 4),
          Text('Photo',
              style: AppTextStyles.caption
                  .copyWith(color: dimColor, fontSize: 13)),
        ],
      );
    }

    // Document preview
    if (msg == '📄 Document') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file, size: 15, color: dimColor),
          const SizedBox(width: 4),
          Text('Document',
              style: AppTextStyles.caption
                  .copyWith(color: dimColor, fontSize: 13)),
        ],
      );
    }

    // Empty message (should not normally happen)
    if (msg.isEmpty) {
      return Text('',
          style: AppTextStyles.caption.copyWith(color: dimColor, fontSize: 13));
    }

    return Text(
      msg,
      style: AppTextStyles.caption.copyWith(color: dimColor, fontSize: 13),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}