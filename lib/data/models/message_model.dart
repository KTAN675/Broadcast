import 'package:flutter/foundation.dart';
import '../../constant/api_constant.dart';

enum MessageType { text, deleted, image, imageGroup, file }
enum MessageStatus { sent, delivered, read, failed }

// Image extensions — backend sometimes sends images with file_type:"file"
const _imageExts = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif', 'bmp'};

class MessageModel {
  final String id;
  final String text;
  final bool isMine;
  final DateTime time;
  final MessageType type;
  final MessageStatus status;
  final MessageModel? replyTo;
  final String? mediaPath;        // local file path (optimistic send)
  final String? fileUrl;          // full remote URL (always percent-encoded)
  final String? originalName;
  final List<String>? mediaPaths; // image group (local)
  final String? senderName;         // display name for batch messages from other teachers

  const MessageModel({
    required this.id,
    required this.text,
    required this.isMine,
    required this.time,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    this.replyTo,
    this.mediaPath,
    this.fileUrl,
    this.originalName,
    this.mediaPaths,
    this.senderName,
  });

  // ─── FACTORY ──────────────────────────────────────────────────────────────

  /// Parses a message from either the group-chat or private-chat history APIs.
  ///
  /// Key differences between the two endpoints:
  ///   • Group  – always sends `file_type` and `original_name` (may be null).
  ///   • Private – never sends `file_type` or `original_name`; only `file_url`.
  ///
  /// This factory handles both shapes transparently.
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final fileType   = json["file_type"] as String?;
    final rawFileUrl = json["file_url"]  as String?;

    // FIX 1 — Private history never sends `original_name`.
    // Derive it from the URL by stripping the server-added timestamp prefix
    // (13 digits + underscore) so the displayed filename is clean.
    final origName = (json["original_name"] as String?)
        ?? _nameFromUrl(rawFileUrl);

    // Only log messages that actually carry file data — avoids flooding
    // logcat with a line for every plain text message.
    assert(() {
      if (fileType != null || rawFileUrl != null || origName != null) {
        debugPrint("MSG fromJson: id=${json['id']} "
            "file_type=$fileType file_url=$rawFileUrl original_name=$origName");
      }
      return true;
    }());

    final type = _resolveType(fileType, rawFileUrl, origName);

    // FIX 2 — Percent-encode the URL before storing it.
    // The server stores filenames with raw spaces, en-dashes, and other
    // non-ASCII characters (e.g. "Message Broadcast – Admin.pdf").
    // Concatenating those raw into a URL produces an invalid URI that
    // image/file widgets will silently fail to load.
    // Uri.encodeFull preserves structural characters (://) while encoding
    // everything unsafe in the path segment.
    String? fullFileUrl;
    if (rawFileUrl != null) {
      fullFileUrl = rawFileUrl.startsWith('http')
          ? rawFileUrl
          : Uri.encodeFull(ApiConstants.fileBaseUrl + rawFileUrl);
    }

    final isMine = json["is_mine"] as bool? ?? false;

    // Resolve status from DB fields:
    // - If it's mine and is_read=true → read (blue ticks)
    // - If it's mine and is_read=false/null → delivered
    // - If it's not mine → delivered (we received it)
    MessageStatus status = MessageStatus.delivered;
    if (isMine) {
      final isRead = json["is_read"] as bool? ?? false;
      status = isRead ? MessageStatus.read : MessageStatus.delivered;
    }

    // Parse nested reply_to object if present
    MessageModel? replyTo;
    final replyJson = json["reply_to"] as Map<String, dynamic>?;
    if (replyJson != null) {
      final replyFileUrl = replyJson["file_url"] as String?;
      String? fullReplyUrl;
      if (replyFileUrl != null) {
        fullReplyUrl = replyFileUrl.startsWith("http")
            ? replyFileUrl
            : Uri.encodeFull(ApiConstants.fileBaseUrl + replyFileUrl);
      }
      replyTo = MessageModel(
        id:         replyJson["id"]?.toString() ?? "",
        text:       replyJson["message"] as String? ?? "",
        isMine:     replyJson["is_mine"] as bool? ?? false,
        time:       DateTime.now(),
        senderName: replyJson["sender_name"] as String?,
        fileUrl:    fullReplyUrl,
        type:       fullReplyUrl != null ? MessageType.file : MessageType.text,
      );
    }

    return MessageModel(
      id:           json["id"]?.toString() ?? "",
      text:         json["message"] as String? ?? "",
      isMine:       isMine,
      time:         DateTime.tryParse(json["createdAt"] as String? ?? "")
          ?.toLocal() ??
          DateTime.now(),
      type:         type,
      status:       status,
      fileUrl:      fullFileUrl,
      originalName: origName,
      senderName:   json["sender_name"] as String?,
      replyTo:      replyTo,
    );
  }

  // ─── TYPE RESOLVER ────────────────────────────────────────────────────────

  static MessageType _resolveType(
      String? fileType,
      String? fileUrl,
      String? originalName,
      ) {
    if (fileUrl == null && fileType == null) return MessageType.text;
    if (fileType == "image") return MessageType.image;
    if (fileType == "document") return MessageType.file;

    // file_type:"file" / null, or private chat (no file_type) — sniff by extension.
    // Prefer originalName (already cleaned) over the raw URL.
    final name = originalName ?? fileUrl ?? "";
    final ext  = name.split('.').last.split('?').first.toLowerCase();
    if (_imageExts.contains(ext)) return MessageType.image;

    return MessageType.file;
  }

  // ─── HELPERS ──────────────────────────────────────────────────────────────

  /// Derives a human-readable filename from a server-generated file URL.
  ///
  /// The server stores files as `{13-digit timestamp}_{originalName}`, e.g.:
  ///   uploads/chat/1773769453711_scaled_1000261910.jpg
  ///
  /// This strips the timestamp prefix and percent-decodes the result.
  /// Returns null if [url] is null or has no path segment.
  static String? _nameFromUrl(String? url) {
    if (url == null) return null;
    final segment = url.split('/').last.split('?').first;
    if (segment.isEmpty) return null;
    // Timestamp prefixes are exactly 13 digits followed by an underscore
    final underscore = segment.indexOf('_');
    final hasTimestampPrefix =
        underscore == 13 && RegExp(r'^\d{13}_').hasMatch(segment);
    final name = hasTimestampPrefix
        ? segment.substring(underscore + 1)
        : segment;
    // Safely decode any percent-encoding; return raw string on failure
    try {
      return Uri.decodeComponent(name);
    } catch (_) {
      return name;
    }
  }

  bool get hasMedia => mediaPath != null || fileUrl != null;

  MessageModel copyWith({
    MessageStatus? status,
    MessageType?   type,
    String?        text,
    String?        mediaPath,
    String?        fileUrl,
    String?        originalName,
    String?        senderName,
  }) {
    return MessageModel(
      id:           id,
      text:         text ?? this.text,
      isMine:       isMine,
      time:         time,
      type:         type ?? this.type,
      status:       status ?? this.status,
      replyTo:      replyTo,
      mediaPath:    mediaPath ?? this.mediaPath,
      fileUrl:      fileUrl ?? this.fileUrl,
      originalName: originalName ?? this.originalName,
      mediaPaths:   mediaPaths,
      senderName:   senderName ?? this.senderName,
    );
  }
}