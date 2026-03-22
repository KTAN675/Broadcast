import 'package:flutter/material.dart';
import '../../../../../data/models/message_model.dart';

class MessageStatusIcon extends StatelessWidget {
  final MessageStatus status;

  const MessageStatusIcon({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sent:
        return const Icon(Icons.check, size: 14, color: Colors.black54);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 14, color: Colors.black54);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 14, color: Colors.blue);
      case MessageStatus.failed:
      // Red exclamation — tappable retry is handled by the bubble shell
        return const Icon(Icons.error_outline_rounded,
            size: 14, color: Colors.redAccent);
    }
  }
}