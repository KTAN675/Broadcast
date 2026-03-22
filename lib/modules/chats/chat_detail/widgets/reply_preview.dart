import 'package:flutter/material.dart';
import '../../../../../constant/app_colors.dart';
import '../../../../../constant/app_textstyle.dart';
import '../../../../../data/models/message_model.dart';

class ReplyPreview extends StatelessWidget {
  final MessageModel replyTo;
  final bool isMine;
  final VoidCallback? onTap;

  const ReplyPreview({
    super.key,
    required this.replyTo,
    required this.isMine,
    this.onTap,
  });

  String get _senderLabel {
    if (replyTo.isMine) return 'You';
    if (replyTo.senderName != null && replyTo.senderName!.isNotEmpty) {
      return replyTo.senderName!;
    }
    return 'Them';
  }

  String get _preview {
    if (replyTo.type == MessageType.image) return '📷 Photo';
    if (replyTo.type == MessageType.file)  return '📄 Document';
    if (replyTo.text.isNotEmpty)           return replyTo.text;
    return 'Message';
  }

  @override
  Widget build(BuildContext context) {
    // Sent bubble (gold) → dark text. Received bubble (white) → also dark text.
    // Both bubbles are light-coloured so we always use dark text.
    const nameColor    = AppColors.chatPrimary;  // gold accent for sender name
    const previewColor = Color(0xFF444444);       // dark grey — readable on both

    // Subtle background tint
    final bgColor = isMine
        ? Colors.black.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.07);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft:     Radius.circular(8),
        topRight:    Radius.circular(8),
        bottomLeft:  Radius.circular(4),
        bottomRight: Radius.circular(4),
      ),
      child: Material(
        color: bgColor,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.chatPrimary.withValues(alpha: 0.15),
          highlightColor: AppColors.chatPrimary.withValues(alpha: 0.08),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppColors.chatPrimary, width: 3.5),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _senderLabel,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: nameColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _preview,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12,
                    color: previewColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}