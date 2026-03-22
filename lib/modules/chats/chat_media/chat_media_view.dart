import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../core/services/image_cache_manager.dart';
import '../../../routes/app_routes.dart';
import '../chat_detail/widgets/image_preview_screen.dart';
import 'package:broadcast/modules/chats/chat_media/chat_media_controller.dart';

class ChatMediaView extends StatelessWidget {
  const ChatMediaView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatMediaController>(
      builder: (c) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leadingWidth: 40,
          leading: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(Icons.arrow_back_ios,
                  color: AppColors.white, size: 20),
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Media, Links & Docs',
                  style: AppTextStyles.title),
              Text(
                c.chat.name,
                style: AppTextStyles.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(44),
            child: _TabBar(controller: c),
          ),
        ),
        body: c.isLoading
            ? const Center(
            child: CircularProgressIndicator(
                color: AppColors.chatPrimary))
            : c.activeTab == 0
            ? _PhotosGrid(controller: c)
            : _DocsList(controller: c),
      ),
    );
  }
}

// ─── TAB BAR ──────────────────────────────────────────────────────────────────

class _TabBar extends StatelessWidget {
  final ChatMediaController controller;
  const _TabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _tab(context, 'Photos & Videos', 0),
        _tab(context, 'Docs', 1),
      ],
    );
  }

  Widget _tab(BuildContext context, String label, int index) {
    final isActive = controller.activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.switchTab(index),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive
                    ? AppColors.chatPrimary
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                color: isActive ? AppColors.chatPrimary : AppColors.grey,
                fontWeight: isActive
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── PHOTOS GRID ──────────────────────────────────────────────────────────────

class _PhotosGrid extends StatelessWidget {
  final ChatMediaController controller;
  static final _cacheManager = ChatImageCacheManager();

  const _PhotosGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    final images = controller.images;

    if (images.isEmpty) {
      return _emptyState('No photos or videos yet');
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
          controller.loadMore();
        }
        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(2),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: images.length + (controller.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == images.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.chatPrimary,
                  ),
                ),
              ),
            );
          }

          final item = images[index];
          return GestureDetector(
            onTap: () => _openPreview(context, images, index),
            child: CachedNetworkImage(
              imageUrl: item.fileUrl,
              cacheManager: _cacheManager,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: AppColors.lightGrey,
                child: const Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: AppColors.chatPrimary,
                    ),
                  ),
                ),
              ),
              errorWidget: (_, __, ___) => Container(
                color: AppColors.lightGrey,
                child: const Icon(Icons.broken_image_outlined,
                    color: AppColors.grey, size: 24),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openPreview(
      BuildContext context, List<ChatMediaItem> images, int index) {
    final paths = images.map((i) => i.fileUrl).toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        settings:
        const RouteSettings(name: AppRoutes.imagePreview),
        builder: (_) => ImagePreviewScreen(
          imagePaths:   paths,
          initialIndex: index,
          senderName:   images[index].isMine
              ? 'You'
              : controller.chat.name,
          time: _formatDate(images[index].createdAt),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';
}

// ─── DOCS LIST ────────────────────────────────────────────────────────────────

class _DocsList extends StatelessWidget {
  final ChatMediaController controller;
  const _DocsList({required this.controller});

  @override
  Widget build(BuildContext context) {
    final docs = controller.docs;

    if (docs.isEmpty) {
      return _emptyState('No documents yet');
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
          controller.loadMore();
        }
        return false;
      },
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: docs.length + (controller.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) => Divider(
          color: AppColors.lightGrey,
          height: 1,
          indent: 72,
        ),
        itemBuilder: (context, index) {
          if (index == docs.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.chatPrimary,
                  ),
                ),
              ),
            );
          }

          final doc = docs[index];
          return _DocTile(item: doc);
        },
      ),
    );
  }
}

class _DocTile extends StatelessWidget {
  final ChatMediaItem item;
  const _DocTile({required this.item});

  String get _ext {
    final name = item.originalName ?? item.fileUrl;
    final parts = name.split('.');
    return parts.length > 1 ? parts.last.toUpperCase() : 'FILE';
  }

  IconData get _icon {
    switch (_ext.toLowerCase()) {
      case 'pdf':  return Icons.picture_as_pdf_outlined;
      case 'doc':
      case 'docx': return Icons.description_outlined;
      case 'xls':
      case 'xlsx': return Icons.table_chart_outlined;
      case 'ppt':
      case 'pptx': return Icons.slideshow_outlined;
      default:     return Icons.insert_drive_file_outlined;
    }
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // File type icon box
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, color: AppColors.chatPrimary, size: 26),
          ),
          const SizedBox(width: 14),
          // Name + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.originalName ?? 'Document',
                  style: AppTextStyles.body.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDate(item.createdAt),
                  style: AppTextStyles.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          // Ext badge
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _ext,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                color: AppColors.chatPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── EMPTY STATE ─────────────────────────────────────────────────────────────

Widget _emptyState(String message) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.perm_media_outlined,
            color: AppColors.grey, size: 56),
        const SizedBox(height: 12),
        Text(message,
            style: AppTextStyles.caption.copyWith(fontSize: 14)),
      ],
    ),
  );
}