import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../constant/app_colors.dart';
import '../../../../../constant/app_textstyle.dart';
import '../../../../../data/models/message_model.dart';
import '../../chat_detail_controller.dart';
import 'bubble_helpers.dart';

class FileBody extends StatelessWidget {
  final MessageModel message;
  const FileBody({super.key, required this.message});

  // ─── FILE METADATA ─────────────────────────────────────────────────────────

  String get _fileName {
    if (message.originalName != null) return message.originalName!;
    if (message.mediaPath != null) return message.mediaPath!.split('/').last;
    if (message.fileUrl != null) {
      final segment = Uri.decodeComponent(
        message.fileUrl!.split('/').last.split('?').first,
      );
      final underscore = segment.indexOf('_');
      if (underscore == 13 && RegExp(r'^\d{13}_').hasMatch(segment)) {
        return segment.substring(underscore + 1);
      }
      return segment;
    }
    return "file";
  }

  String get _ext {
    final parts = _fileName.split('.');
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
      case 'json':
      case 'txt':  return Icons.article_outlined;
      case 'zip':
      case 'rar':  return Icons.folder_zip_outlined;
      default:     return Icons.insert_drive_file_outlined;
    }
  }

  // ─── COLOR HELPERS ─────────────────────────────────────────────────────────
  // Both sent (gold) and received (white) bubbles use black content so the
  // file metadata is always high-contrast and readable on both backgrounds.

  Color _iconBg(bool isMine) =>
      Colors.black.withValues(alpha: isMine ? 0.12 : 0.08);

  Color _iconColor(bool isMine) => Colors.black;

  Color _nameColor(bool isMine) => Colors.black;

  Color _extColor(bool isMine) => Colors.black54;

  Color _tapColor(bool isMine) => Colors.black54;

  Color _actionBg(bool isMine) =>
      Colors.black.withValues(alpha: isMine ? 0.12 : 0.08);

  Color _actionIcon(bool isMine) => Colors.black;

  Color _spinnerColor(bool isMine) => Colors.black;

  // ─── BUILD ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;

    return GetBuilder<ChatDetailController>(
      builder: (ctrl) {
        final remoteUrl   = message.fileUrl;
        final localPath   = message.mediaPath ?? ctrl.localPath(remoteUrl ?? '');
        final downloading = remoteUrl != null && ctrl.isDownloading(remoteUrl);
        final isReady     = localPath != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [

            // ── File card ─────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isMine
                    ? Colors.black.withValues(alpha: 0.1)
                    : AppColors.lightGrey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // File type icon
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _iconBg(isMine),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_icon, color: _iconColor(isMine), size: 22),
                  ),

                  const SizedBox(width: 10),

                  // Filename + ext row
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _fileName,
                          style: AppTextStyles.caption.copyWith(
                            color: _nameColor(isMine),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _ext,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                                color: _extColor(isMine),
                              ),
                            ),
                            if (isReady) ...[
                              const SizedBox(width: 6),
                              Text(
                                "Tap to open",
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10,
                                  color: _tapColor(isMine),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Download / open action
                  _ActionButton(
                    downloading: downloading,
                    localPath:   localPath,
                    remoteUrl:   remoteUrl,
                    fileName:    _fileName,
                    ctrl:        ctrl,
                    bgColor:     _actionBg(isMine),
                    iconColor:   _actionIcon(isMine),
                    spinnerColor: _spinnerColor(isMine),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 4),
            BubbleTimestamp(message: message),
          ],
        );
      },
    );
  }
}

// ─── ACTION BUTTON ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final bool downloading;
  final String? localPath;
  final String? remoteUrl;
  final String fileName;
  final ChatDetailController ctrl;
  final Color bgColor;
  final Color iconColor;
  final Color spinnerColor;

  const _ActionButton({
    required this.downloading,
    required this.localPath,
    required this.remoteUrl,
    required this.fileName,
    required this.ctrl,
    required this.bgColor,
    required this.iconColor,
    required this.spinnerColor,
  });

  @override
  Widget build(BuildContext context) {

    // Spinner while downloading
    if (downloading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: spinnerColor,
        ),
      );
    }

    // File already on device — open instantly
    if (localPath != null) {
      return GestureDetector(
        onTap: () => ctrl.openLocalFile(localPath!),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(Icons.open_in_new_rounded, color: iconColor, size: 18),
        ),
      );
    }

    // Remote file — tap to download then auto-open
    if (remoteUrl != null) {
      return GestureDetector(
        onTap: () => ctrl.downloadAndOpen(remoteUrl!, fileName),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(Icons.download_rounded, color: iconColor, size: 20),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}