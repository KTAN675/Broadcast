import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';
import '../../../../data/models/message_model.dart';
import 'image_preview_screen.dart';
import 'message_status_icon.dart';

class ImageGroupBubble extends StatelessWidget {
  final MessageModel message;

  const ImageGroupBubble({super.key, required this.message});

  static const int _maxVisible = 4;

  void _openPreview(BuildContext context, List<String> paths, int index) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ImagePreviewScreen(
        imagePaths: paths,
        initialIndex: index,
        senderName: message.isMine ? "You" : "Student",
        time: _formatTime(message.time),
      ),
    ));
  }

  String _formatTime(DateTime t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  Color get _bubbleColor =>
      message.isMine ? AppColors.chatPrimary : Colors.white;

  Color get _subtleColor =>
      message.isMine ? Colors.black54 : Colors.black45;

  BorderRadius get _borderRadius => BorderRadius.only(
    topLeft: const Radius.circular(16),
    topRight: const Radius.circular(16),
    bottomLeft: Radius.circular(message.isMine ? 16 : 4),
    bottomRight: Radius.circular(message.isMine ? 4 : 16),
  );

  // Inner radius for image grid (slightly less than outer)
  BorderRadius get _innerRadius => BorderRadius.only(
    topLeft: const Radius.circular(13),
    topRight: const Radius.circular(13),
  );

  @override
  Widget build(BuildContext context) {
    final paths = message.mediaPaths ?? [];
    final total = paths.length;
    final visibleCount = total.clamp(1, _maxVisible);
    final extraCount = total > _maxVisible ? total - _maxVisible + 1 : 0;

    return Align(
      alignment:
      message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: _bubbleColor,
          borderRadius: _borderRadius,
          border: Border.all(
            color: message.isMine ? AppColors.chatPrimary : Colors.white,
            width: 3,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [

            // IMAGE GRID — same 1px padding as single image
            Padding(
              padding: const EdgeInsets.fromLTRB(1, 1, 1, 0),
              child: ClipRRect(
                borderRadius: _innerRadius,
                child: _buildGrid(
                    context, paths, visibleCount, extraCount),
              ),
            ),

            // CAPTION + TIMESTAMP
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (message.text.isNotEmpty)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          message.text,
                          style: AppTextStyles.message.copyWith(
                            color: Colors.black,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(message.time),
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          color: _subtleColor,
                        ),
                      ),
                      if (message.isMine) ...[
                        const SizedBox(width: 4),
                        MessageStatusIcon(status: message.status),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<String> paths,
      int visibleCount, int extraCount) {
    // 1 image
    if (visibleCount == 1) {
      return _thumb(context, paths, 0, 0,
          width: double.infinity, height: 220);
    }

    // 2 images — side by side
    if (visibleCount == 2) {
      return Row(
        children: [
          Expanded(
              child: _thumb(context, paths, 0, 0, height: 180)),
          const SizedBox(width: 2),
          Expanded(
              child: _thumb(context, paths, 1, 0, height: 180)),
        ],
      );
    }

    // 3 images — 1 big left + 2 stacked right
    if (visibleCount == 3) {
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: _thumb(context, paths, 0, 0, height: 220),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [
                _thumb(context, paths, 1, 0, height: 109),
                const SizedBox(height: 2),
                _thumb(context, paths, 2, 0, height: 109),
              ],
            ),
          ),
        ],
      );
    }

    // 4+ images — 2x2 grid
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _thumb(context, paths, 0, 0, height: 130)),
            const SizedBox(width: 2),
            Expanded(
                child: _thumb(context, paths, 1, 0, height: 130)),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(
                child: _thumb(context, paths, 2, 0, height: 130)),
            const SizedBox(width: 2),
            Expanded(
              child: _thumb(context, paths, 3, extraCount,
                  height: 130),
            ),
          ],
        ),
      ],
    );
  }

  Widget _thumb(
      BuildContext context,
      List<String> paths,
      int index,
      int extraCount, {
        double? width,
        required double height,
      }) {
    final isExtra = extraCount > 0 && index == _maxVisible - 1;

    return GestureDetector(
      onTap: () => _openPreview(context, paths, index),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(paths[index]),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.lightGrey,
                child: const Icon(Icons.broken_image,
                    color: AppColors.grey),
              ),
            ),
            if (isExtra)
              Container(
                color: Colors.black.withValues(alpha: 0.55),
                child: Center(
                  child: Text(
                    "+$extraCount",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}