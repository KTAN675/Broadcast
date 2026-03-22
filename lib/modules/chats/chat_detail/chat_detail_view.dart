import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../data/models/message_model.dart';
import '../../../routes/app_routes.dart';
import '../navigation/chats_navigator.dart';
import 'chat_detail_controller.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_input_bar.dart';

class ChatDetailView extends GetView<ChatDetailController> {
  const ChatDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatDetailController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.background,
          resizeToAvoidBottomInset: true,
          appBar: _buildAppBar(controller),
          body: Column(
            children: [
              Expanded(
                child: controller.isLoadingInitial
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.chatPrimary,
                  ),
                )
                    : ListView.builder(
                  controller: controller.scrollController,
                  physics: const ClampingScrollPhysics(),
                  reverse: true,
                  padding: const EdgeInsets.only(
                    left: 12,
                    right: 12,
                    top: 4,
                    bottom: 8,
                  ),
                  itemCount: controller.chatItems.length + 1,
                  itemBuilder: (context, index) {
                    final items = controller.chatItems;

                    if (index == items.length) {
                      return _TopIndicator(
                        isLoading: controller.isLoadingMore,
                        hasMore: controller.hasMoreMessages,
                      );
                    }

                    final item = items[items.length - 1 - index];

                    if (item is String) {
                      return _DateSeparator(label: item);
                    }

                    final msg = item as MessageModel;

                    // Seen label — only for private chats, hide if receiver replied after
                    final lastReadId = controller.isPrivate
                        ? controller.messages
                        .where((m) => m.isMine && m.status == MessageStatus.read)
                        .fold<String?>(null, (best, m) {
                      if (best == null) return m.id;
                      final bestMsg = controller.messages
                          .firstWhereOrNull((x) => x.id == best);
                      return (bestMsg != null && m.time.isAfter(bestMsg.time))
                          ? m.id : best;
                    })
                        : null;
                    final lastReadMsg2 = lastReadId != null
                        ? controller.messages.firstWhereOrNull((m) => m.id == lastReadId)
                        : null;
                    final hasReplyAfterSeen = lastReadMsg2 != null &&
                        controller.messages.any(
                                (m) => !m.isMine && m.time.isAfter(lastReadMsg2.time));
                    final showSeen = lastReadId != null &&
                        !hasReplyAfterSeen &&
                        msg.isMine &&
                        msg.id == lastReadId;

                    final isHighlighted = controller.highlightedMessageId == msg.id;

                    return AnimatedContainer(
                      key: controller.keyForMessage(msg.id),
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isHighlighted
                            ? AppColors.chatPrimary.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MessageBubble(
                            message: msg,
                            onSwipeReply: () => controller.setReply(msg),
                            onReplyTap: msg.replyTo != null
                                ? () => controller.scrollToMessage(msg.replyTo!.id)
                                : null,
                          ),
                          if (showSeen)
                            Padding(
                              padding: const EdgeInsets.only(right: 12, bottom: 2),
                              child: Text(
                                'Seen',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // ── TYPING INDICATOR ──────────────────────────────────────────
              // Sits between the message list and the input bar — never hidden
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: (controller.otherUserTyping && controller.isPrivate)
                    ? const _TypingIndicator()
                    : const SizedBox.shrink(),
              ),

              // Show input bar based on permissions
              if (controller.canSendMessages)
                ChatInputBar(
                  controller: controller.textController,
                  replyingTo: controller.replyingTo,
                  onSend: controller.sendMessage,
                  onClearReply: controller.clearReply,
                  onImageSelected: (path) => controller.sendImage(path),
                  onFileSelected: (path, name) =>
                      controller.sendFile(path, name),
                  onImageWithCaption: (path, caption) =>
                      controller.sendImageWithCaption(path, caption),
                  onImagesSelected: (paths) => controller.sendImages(paths),
                )
              else if (!controller.isPrivate && controller.isStudent)
                _BatchChatFooter(), // Show only for students in batch chats
              // For teachers in batch chats, they see nothing (input bar already shown by canSendMessages)
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(ChatDetailController controller) {
    String subtitle = "tap here for contact info";
    Color subtitleColor = AppColors.grey;

    if (!controller.isPrivate) {
      if (controller.isStudent) {
        subtitle = "Announcements • Read only";
        subtitleColor = AppColors.chatPrimary;
      } else if (controller.isTeacher) {
        subtitle = "Batch Group • Teachers can post";
        subtitleColor = AppColors.chatPrimary;
      }
    }

    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leadingWidth: 30,
      leading: Builder(
        builder: (context) => GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Padding(
            padding: EdgeInsets.only(left: 8),
            child:
            Icon(Icons.arrow_back_ios, color: AppColors.white, size: 20),
          ),
        ),
      ),
      title: GestureDetector(
        onTap: () {
          // Only navigate to contact info for private chats
          if (controller.isPrivate) {
            ChatsNavigator.navigatorKey.currentState?.pushNamed(
              AppRoutes.contactInfo,
              arguments: controller.chat,
            );
          }
        },
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.lightGrey,
              backgroundImage: controller.chat.avatarUrl != null
                  ? NetworkImage(controller.chat.avatarUrl!)
                  : null,
              child: controller.chat.avatarUrl == null
                  ? Text(
                controller.chat.name.isNotEmpty
                    ? controller.chat.name[0].toUpperCase()
                    : '?',
                style: AppTextStyles.body.copyWith(fontSize: 14),
              )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.chat.name,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),

            // Show role badge for batch chats
            if (!controller.isPrivate)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: controller.isStudent
                      ? AppColors.chatPrimary.withValues(alpha: 0.2)
                      : AppColors.background.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  controller.isStudent ? 'READ ONLY' : 'TEACHER',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10,
                    color: controller.isStudent
                        ? AppColors.chatPrimary
                        : AppColors.background,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── TOP INDICATOR ────────────────────────────────────────────────────────────

class _TopIndicator extends StatelessWidget {
  final bool isLoading;
  final bool hasMore;

  const _TopIndicator({required this.isLoading, required this.hasMore});

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              color: AppColors.chatPrimary,
              strokeWidth: 2,
            ),
          ),
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "No more messages",
              style: AppTextStyles.caption.copyWith(
                  fontSize: 11, color: AppColors.grey),
            ),
          ),
        ),
      );
    }

    return const SizedBox(height: 4);
  }
}

// ─── DATE SEPARATOR ───────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  final String label;
  const _DateSeparator({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}

// ─── TYPING INDICATOR ────────────────────────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, top: 4, bottom: 6),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BouncingDot(delay: 0),
            SizedBox(width: 5),
            _BouncingDot(delay: 200),
            SizedBox(width: 5),
            _BouncingDot(delay: 400),
          ],
        ),
      ),
    );
  }
}

// ─── BOUNCING DOT ─────────────────────────────────────────────────────────────

class _BouncingDot extends StatefulWidget {
  final int delay;
  const _BouncingDot({required this.delay});

  @override
  State<_BouncingDot> createState() => _BouncingDotState();
}

class _BouncingDotState extends State<_BouncingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _anim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -7), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -7, end: 0), weight: 25),
      TweenSequenceItem(tween: ConstantTween(0), weight: 50),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _anim.value),
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.chatPrimary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _BatchChatFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(
          top: BorderSide(
            color: AppColors.chatPrimary.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: AppColors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            "This is a read-only announcement chat",
            style: AppTextStyles.caption.copyWith(
              color: AppColors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── BATCH CHAT FOOTER ───────────────────────────────────────────────────────