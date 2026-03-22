import 'package:flutter/material.dart';
import '../../../../../constant/app_textstyle.dart';
import '../../../../../data/models/message_model.dart';
import '../message_status_icon.dart';

// ─── SHARED COLORS ────────────────────────────────────────────────────────────

const Color kBubbleSent     = Color(0xFFD3AF37);
const Color kBubbleReceived = Colors.white;
const Color kTextColor      = Colors.black;

Color subtleColor(bool isMine) =>
    isMine ? Colors.black54 : Colors.black45;

// ─── TIMESTAMP WIDGET ─────────────────────────────────────────────────────────

class BubbleTimestamp extends StatelessWidget {
  final MessageModel message;

  const BubbleTimestamp({super.key, required this.message});

  String get _time {
    final h = message.time.hour.toString().padLeft(2, '0');
    final m = message.time.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  @override
  Widget build(BuildContext context) {
    final isFailed = message.status == MessageStatus.failed;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFailed && message.isMine) ...[
          Text(
            "Tap to retry",
            style: AppTextStyles.caption.copyWith(
              fontSize: 10,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(width: 4),
        ],
        Text(
          _time,
          style: AppTextStyles.caption.copyWith(
            fontSize: 10,
            color: isFailed ? Colors.redAccent : subtleColor(message.isMine),
          ),
        ),
        // No tick icons — read status shown as "Seen" label on last read message
      ],
    );
  }
}