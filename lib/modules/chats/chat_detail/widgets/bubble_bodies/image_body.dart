import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../constant/app_colors.dart';
import '../../../../../constant/app_textstyle.dart';
import '../../../../../core/services/image_cache_manager.dart';
import '../../../../../data/models/message_model.dart';
import '../../../../../routes/app_routes.dart';
import '../../../navigation/chats_navigator.dart';
import '../../chat_detail_controller.dart';
import 'bubble_helpers.dart';

class ImageBody extends StatelessWidget {
  final MessageModel message;
  const ImageBody({super.key, required this.message});

  static const double _imageHeight = 220.0;

  // Single shared cache manager instance — auth is handled inside it
  // so the cache key is purely the URL. Scroll up/down never re-fetches.
  static final _cacheManager = ChatImageCacheManager();

  void _openPreview(BuildContext context) {
    final ctrl = Get.find<ChatDetailController>();
    final path = message.mediaPath ?? message.fileUrl ?? "";
    final allPaths = ctrl.allImagePaths;
    final index = ctrl.imageIndexOf(path);

    // Use the actual chat participant's name instead of hardcoding "Student"
    final senderName = message.isMine ? "You" : ctrl.chat.name;

    ChatsNavigator.navigatorKey.currentState?.pushNamed(
      AppRoutes.imagePreview,
      arguments: {
        'imagePaths': allPaths.isEmpty ? [path] : allPaths,
        'initialIndex': index < 0 ? 0 : index,
        'senderName': senderName,
        'time': _formatTime(message.time),
      },
    );
  }

  String _formatTime(DateTime t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    final hasCaption = message.text.trim().isNotEmpty;

    return GestureDetector(
      onTap: () => _openPreview(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(1, 1, 1, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _buildImage(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
            child: hasCaption
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    message.text,
                    style: AppTextStyles.message
                        .copyWith(color: kTextColor, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 6),
                BubbleTimestamp(message: message),
              ],
            )
                : Align(
              alignment: Alignment.bottomRight,
              child: BubbleTimestamp(message: message),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    // Local optimistic (just sent) — no network needed
    if (message.mediaPath != null) {
      return Image.file(
        File(message.mediaPath!),
        width: double.infinity,
        height: _imageHeight,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, __, ___) => _fallback(message.fileUrl),
      );
    }

    // Remote — loaded once, cached to disk by ChatImageCacheManager.
    // Scrolling up/down reads from disk cache — zero network hits.
    if (message.fileUrl != null) {
      return CachedNetworkImage(
        imageUrl: message.fileUrl!,
        // NO httpHeaders here — auth is handled inside the cache manager.
        // This means the cache key is the raw URL, so the disk cache is
        // always hit on subsequent renders regardless of token changes.
        cacheManager: _cacheManager,
        width: double.infinity,
        height: _imageHeight,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        fadeInDuration: const Duration(milliseconds: 200),
        placeholder: (_, __) => _placeholder(),
        errorWidget: (_, url, error) {
          _cacheManager.removeFile(url);
          return _fallback(url);
        },
      );
    }

    return _fallback(null);
  }

  Widget _placeholder() => Container(
    width: double.infinity,
    height: _imageHeight,
    color: AppColors.lightGrey,
    child: const Center(
      child: CircularProgressIndicator(
        color: AppColors.chatPrimary,
        strokeWidth: 2,
      ),
    ),
  );

  Widget _fallback(String? url) => Container(
    width: double.infinity,
    height: _imageHeight,
    color: AppColors.lightGrey,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.broken_image_outlined,
            color: AppColors.grey, size: 36),
        const SizedBox(height: 6),
        Text(
          "Image unavailable",
          style: TextStyle(
            color: AppColors.grey,
            fontSize: 12,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    ),
  );
}