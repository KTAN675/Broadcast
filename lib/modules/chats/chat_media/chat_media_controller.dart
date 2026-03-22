import 'dart:developer';

import 'package:get/get.dart';

import '../../../constant/api_constant.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/repositories/chat_repo.dart';

// ─── MEDIA ITEM MODEL ─────────────────────────────────────────────────────────

enum MediaKind { image, document }

class ChatMediaItem {
  final int id;
  final String fileUrl;
  final MediaKind kind;
  final String? originalName;
  final String? caption;
  final bool isMine;
  final DateTime createdAt;

  ChatMediaItem({
    required this.id,
    required this.fileUrl,
    required this.kind,
    this.originalName,
    this.caption,
    required this.isMine,
    required this.createdAt,
  });

  static const _imageExts = {
    'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif', 'bmp'
  };

  factory ChatMediaItem.fromJson(Map<String, dynamic> j) {
    final rawUrl   = j['file_url'] as String? ?? '';
    final fileType = j['file_type'] as String?;
    final origName = j['original_name'] as String?;

    // Resolve full URL
    final fullUrl = rawUrl.startsWith('http')
        ? rawUrl
        : Uri.encodeFull('${ApiConstants.fileBaseUrl}$rawUrl');

    // Resolve kind
    MediaKind kind;
    if (fileType == 'image') {
      kind = MediaKind.image;
    } else {
      final ext = (origName ?? rawUrl).split('.').last.toLowerCase();
      kind = _imageExts.contains(ext) ? MediaKind.image : MediaKind.document;
    }

    return ChatMediaItem(
      id:           j['id'] as int? ?? 0,
      fileUrl:      fullUrl,
      kind:         kind,
      originalName: origName,
      caption:      (j['message'] as String?)?.isNotEmpty == true
          ? j['message'] as String : null,
      isMine:       j['is_mine'] as bool? ?? false,
      createdAt:    DateTime.tryParse(j['createdAt'] as String? ?? '')
          ?.toLocal() ?? DateTime.now(),
    );
  }
}

// ─── CONTROLLER ───────────────────────────────────────────────────────────────

class ChatMediaController extends GetxController {

  final ChatModel chat;
  ChatMediaController(this.chat);

  // ── State ──────────────────────────────────────────────────────────────────
  List<ChatMediaItem> items      = [];
  bool isLoading                 = true;
  bool isLoadingMore             = false;
  bool hasMore                   = true;
  int  _page                     = 1;
  static const int _limit        = 30;

  // Which tab is active: 0 = Photos/Videos, 1 = Docs
  int activeTab = 0;

  List<ChatMediaItem> get images =>
      items.where((i) => i.kind == MediaKind.image).toList();

  List<ChatMediaItem> get docs =>
      items.where((i) => i.kind == MediaKind.document).toList();

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _fetch();
  }

  void switchTab(int index) {
    activeTab = index;
    update();
  }

  // ── Data ───────────────────────────────────────────────────────────────────

  Future<void> _fetch() async {
    isLoading = true;
    update();

    try {
      final res = await _callApi(page: 1);
      final body = res.body;
      if (res.statusCode == 200 &&
          body is Map<String, dynamic> &&
          body['success'] == true) {
        final raw = body['data'] as List? ?? [];
        items   = raw.map((e) =>
            ChatMediaItem.fromJson(e as Map<String, dynamic>)).toList();
        hasMore = (body['page'] as int? ?? 1) <
            (body['totalPages'] as int? ?? 1);
        _page   = 1;
      }
    } catch (e) {
      log('ChatMedia fetch error: $e');
    }

    isLoading = false;
    update();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    update();

    try {
      final res = await _callApi(page: _page + 1);
      final body = res.body;
      if (res.statusCode == 200 &&
          body is Map<String, dynamic> &&
          body['success'] == true) {
        final raw = body['data'] as List? ?? [];
        final newItems = raw.map((e) =>
            ChatMediaItem.fromJson(e as Map<String, dynamic>)).toList();
        items.addAll(newItems);
        _page++;
        hasMore = _page < (body['totalPages'] as int? ?? 1);
      }
    } catch (e) {
      log('ChatMedia loadMore error: $e');
    }

    isLoadingMore = false;
    update();
  }

  Future<Response> _callApi({required int page}) {
    final repo = Get.find<ChatRepo>();
    if (chat.isGroup) {
      return repo.getChatMedia(
        chatType: 'batch',
        batchId:  int.tryParse(chat.id),
        page:     page,
        limit:    _limit,
      );
    } else {
      return repo.getChatMedia(
        chatType:    'private',
        otherUserId: int.tryParse(chat.id),
        page:        page,
        limit:       _limit,
      );
    }
  }
}