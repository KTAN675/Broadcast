import '../../constant/api_constant.dart';

class ChatModel {
  final String id;
  final String name;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isGroup;
  final bool isPinned;
  final String? avatarUrl;
  final String? phone;
  final int? memberCount;
  final String? about;
  /// How many consecutive unread photos are at the end of this conversation.
  /// Shown as "📷 3 Photos" in the subtitle when > 0 and lastMessage is empty.
  final int photoCount;

  ChatModel({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.isGroup,
    this.isPinned    = false,
    this.avatarUrl,
    this.phone,
    this.memberCount,
    this.about,
    this.photoCount  = 0,
  });

  // ─── FROM CONVERSATIONS API ───────────────────────────────────────────────
  factory ChatModel.fromConversation(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? '';

    if (type == 'private') {
      final user = json['user'] as Map<String, dynamic>? ?? {};
      // If last_message is empty but a file exists → treat as 1 photo
      final lastMsg  = json['last_message'] as String? ?? '';
      final hasFile  = (json['file'] as String? ?? '').isNotEmpty;
      return ChatModel(
        id:          user['id']?.toString() ?? '',
        name:        user['name'] as String? ?? '',
        lastMessage: lastMsg,
        time:        json['time'] as String? ?? '',
        unreadCount: json['unread_count'] as int? ?? 0,
        isGroup:     false,
        avatarUrl:   _toFullUrl(user['profile_image'] as String?
            ?? user['avatar_url'] as String?),
        photoCount:  (lastMsg.isEmpty && hasFile) ? 1 : 0,
      );
    } else {
      final batch = json['batch'] as Map<String, dynamic>? ?? {};
      return ChatModel(
        id:          batch['id']?.toString() ?? '',
        name:        batch['name'] as String? ?? '',
        lastMessage: json['last_message'] as String? ?? '',
        time:        json['time'] as String? ?? '',
        unreadCount: 0,
        isGroup:     true,
      );
    }
  }

  // ─── FROM BATCH API ───────────────────────────────────────────────────────
  factory ChatModel.fromBatch(Map<String, dynamic> json) {
    return ChatModel(
      id:          json['id']?.toString() ?? '',
      name:        json['name'] as String? ?? '',
      lastMessage: '',
      time:        '',
      unreadCount: 0,
      isGroup:     true,
      memberCount: json['student_count'] as int?,
    );
  }

  // ─── FROM CACHE ───────────────────────────────────────────────────────────
  factory ChatModel.fromCache(Map<String, dynamic> json) {
    return ChatModel(
      id:          json['id']?.toString() ?? '',
      name:        json['name'] as String? ?? '',
      lastMessage: json['lastMessage'] as String? ?? '',
      time:        json['time'] as String? ?? '',
      unreadCount: json['unreadCount'] as int? ?? 0,
      isGroup:     json['isGroup'] as bool? ?? true,
      isPinned:    json['isPinned'] as bool? ?? false,
      memberCount: json['memberCount'] as int?,
      avatarUrl:   (json['avatarUrl'] as String?)?.isNotEmpty == true
          ? json['avatarUrl'] as String : null,
      photoCount:  json['photoCount'] as int? ?? 0,
    );
  }

  // ─── FROM JSON (generic) ──────────────────────────────────────────────────
  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id:          json['id']?.toString() ?? '',
      name:        json['name'] as String? ?? '',
      lastMessage: json['lastMessage'] as String?
          ?? json['last_message'] as String? ?? '',
      time:        json['time'] as String? ?? '',
      unreadCount: json['unreadCount'] as int?
          ?? json['unread_count'] as int? ?? 0,
      isGroup:     json['isGroup'] as bool?
          ?? json['is_group'] as bool? ?? false,
      isPinned:    json['isPinned'] as bool?
          ?? json['is_pinned'] as bool? ?? false,
      avatarUrl:   json['avatarUrl'] as String?
          ?? json['avatar_url'] as String?,
      phone:       json['phone'] as String?,
      memberCount: json['memberCount'] as int?
          ?? json['member_count'] as int?,
      about:       json['about'] as String?,
      photoCount:  json['photoCount'] as int? ?? 0,
    );
  }

  // ─── TO CACHE MAP ─────────────────────────────────────────────────────────
  Map<String, dynamic> toCache() => {
    'id':          id,
    'name':        name,
    'lastMessage': lastMessage,
    'time':        time,
    'isGroup':     isGroup,
    'isPinned':    isPinned,
    'memberCount': memberCount ?? 0,
    'avatarUrl':   avatarUrl ?? '',
    'unreadCount': unreadCount,
    'photoCount':  photoCount,
  };

  // ─── COPY WITH ────────────────────────────────────────────────────────────
  ChatModel copyWith({
    int?    unreadCount,
    bool?   isPinned,
    String? lastMessage,
    String? time,
    String? about,
    int?    photoCount,
  }) {
    return ChatModel(
      id:          id,
      name:        name,
      lastMessage: lastMessage ?? this.lastMessage,
      time:        time        ?? this.time,
      unreadCount: unreadCount ?? this.unreadCount,
      isGroup:     isGroup,
      isPinned:    isPinned    ?? this.isPinned,
      avatarUrl:   avatarUrl,
      phone:       phone,
      memberCount: memberCount,
      about:       about       ?? this.about,
      photoCount:  photoCount  ?? this.photoCount,
    );
  }
}

String? _toFullUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${ApiConstants.fileBaseUrl}$path';
}