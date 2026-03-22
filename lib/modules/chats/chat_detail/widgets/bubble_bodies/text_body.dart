import 'package:flutter/material.dart';
import '../../../../../constant/app_textstyle.dart';
import '../../../../../data/models/message_model.dart';
import 'bubble_helpers.dart';

class TextBody extends StatelessWidget {
  final MessageModel message;
  const TextBody({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message.text,
          style: AppTextStyles.message.copyWith(
            color: kTextColor,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 2),
        BubbleTimestamp(message: message),
      ],
    );
  }
}