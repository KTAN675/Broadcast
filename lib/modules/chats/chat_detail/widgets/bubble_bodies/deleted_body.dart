import 'package:flutter/material.dart';
import '../../../../../constant/app_textstyle.dart';
import '../../../../../data/models/message_model.dart';
import 'bubble_helpers.dart';

class DeletedBody extends StatelessWidget {
  final MessageModel message;
  const DeletedBody({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.block, size: 14, color: subtleColor(message.isMine)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            message.isMine
                ? "You deleted this message."
                : "This message was deleted.",
            style: AppTextStyles.caption.copyWith(
              fontStyle: FontStyle.italic,
              color: subtleColor(message.isMine),
            ),
          ),
        ),
        const SizedBox(width: 8),
        BubbleTimestamp(message: message),
      ],
    );
  }
}