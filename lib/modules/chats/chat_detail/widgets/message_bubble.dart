import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../data/models/message_model.dart';
import '../chat_detail_controller.dart';
import 'bubble_bodies/deleted_body.dart';
import 'bubble_bodies/file_body.dart';
import 'bubble_bodies/image_body.dart';
import 'bubble_bodies/text_body.dart';
import 'image_group_bubble.dart';
import 'reply_preview.dart';

/// Thin shell widget responsible only for:
///  - Swipe-to-reply gesture (bidirectional, matching WhatsApp)
///  - Tap on failed bubble → retry
///  - Aligning the bubble left / right
///  - Delegating content to the correct body widget
///
/// Reactions removed entirely.
class MessageBubble extends StatefulWidget {
  final MessageModel message;
  final VoidCallback? onSwipeReply;
  final VoidCallback? onReplyTap;

  const MessageBubble({
    super.key,
    required this.message,
    this.onSwipeReply,
    this.onReplyTap,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  double _dragOffset = 0;
  bool _replyTriggered = false;
  static const double _triggerThreshold = 60.0;
  static const double _maxDrag = 80.0;

  bool get _isMine => widget.message.isMine;
  bool get _isFailed => widget.message.status == MessageStatus.failed;

  // ─── SWIPE TO REPLY ─────────────────────────────────────────────────────────

  void _onDragUpdate(DragUpdateDetails d) {
    double newOffset;
    if (_isMine) {
      newOffset = (_dragOffset + d.delta.dx).clamp(-_maxDrag, 0.0);
    } else {
      newOffset = (_dragOffset + d.delta.dx).clamp(0.0, _maxDrag);
    }
    setState(() => _dragOffset = newOffset);

    if (_dragOffset.abs() >= _triggerThreshold && !_replyTriggered) {
      _replyTriggered = true;
      HapticFeedback.mediumImpact();
    }
  }

  void _onDragEnd(DragEndDetails _) {
    if (_replyTriggered) widget.onSwipeReply?.call();
    _replyTriggered = false;
    setState(() => _dragOffset = 0);
  }

  // ─── RETRY ──────────────────────────────────────────────────────────────────

  void _onTap() {
    if (!_isFailed) return;
    if (Get.isRegistered<ChatDetailController>()) {
      Get.find<ChatDetailController>().retryMessage(widget.message);
    }
  }

  // ─── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final replyProgress =
    (_dragOffset.abs() / _triggerThreshold).clamp(0.0, 1.0);

    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      // Tap only fires retry on failed messages — no reaction long-press.
      onTap: _isFailed ? _onTap : null,
      child: Column(
        crossAxisAlignment:
        _isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _ReplyHintIcon(progress: replyProgress, isMine: _isMine),
              Transform.translate(
                offset: Offset(_dragOffset, 0),
                child: _BubbleShell(message: widget.message, onReplyTap: widget.onReplyTap),
              ),
            ],
          ),
          // ReactionRow removed
        ],
      ),
    );
  }
}

// ─── REPLY HINT ICON ──────────────────────────────────────────────────────────

class _ReplyHintIcon extends StatelessWidget {
  final double progress;
  final bool isMine;

  const _ReplyHintIcon({required this.progress, required this.isMine});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(
            left: isMine ? 0 : 8,
            right: isMine ? 8 : 0,
          ),
          child: Opacity(
            opacity: progress,
            child: Transform.scale(
              scale: 0.6 + (progress * 0.4),
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF2A2A2A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.reply,
                    color: Color(0xFFD3AF37), size: 18),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── BUBBLE SHELL ─────────────────────────────────────────────────────────────

class _BubbleShell extends StatelessWidget {
  final MessageModel message;
  final VoidCallback? onReplyTap;

  const _BubbleShell({required this.message, this.onReplyTap});

  bool get _isMine => message.isMine;
  bool get _isFailed => message.status == MessageStatus.failed;

  Color get _bubbleColor {
    if (_isFailed) return const Color(0xFF3A1A1A); // dark red tint on failure
    return _isMine ? const Color(0xFFD3AF37) : Colors.white;
  }

  BorderRadius get _borderRadius => BorderRadius.only(
    topLeft: const Radius.circular(16),
    topRight: const Radius.circular(16),
    bottomLeft: Radius.circular(_isMine ? 16 : 4),
    bottomRight: Radius.circular(_isMine ? 4 : 16),
  );

  bool get _isMediaMessage =>
      message.type == MessageType.image &&
          (message.mediaPath != null || message.fileUrl != null);

  @override
  Widget build(BuildContext context) {
    if (message.type == MessageType.imageGroup &&
        message.mediaPaths != null) {
      return ImageGroupBubble(message: message);
    }

    return Align(
      alignment: _isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: _isMediaMessage
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: _bubbleColor,
            borderRadius: _borderRadius,
            // Red border on failed to make it extra obvious
            border: _isFailed
                ? Border.all(color: Colors.redAccent.withValues(alpha: 0.5), width: 1)
                : _isMediaMessage
                ? Border.all(color: _bubbleColor, width: 3)
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.replyTo != null)
                Padding(
                  padding: _isMediaMessage
                      ? const EdgeInsets.fromLTRB(10, 8, 10, 0)
                      : EdgeInsets.zero,
                  child: ReplyPreview(
                    replyTo: message.replyTo!,
                    isMine: _isMine,
                    onTap: onReplyTap,
                  ),
                ),
              _buildBody(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (message.type) {
      case MessageType.image:
        return ImageBody(message: message);
      case MessageType.file:
        return FileBody(message: message);
      case MessageType.deleted:
        return DeletedBody(message: message);
      case MessageType.text:
      case MessageType.imageGroup:
        return TextBody(message: message);
    }
  }
}