import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/api_constant.dart';
import '../../../core/services/websocket_service.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/repositories/chat_repo.dart';
import '../updates/updates_controller.dart';
import 'widgets/chat_more_sheet.dart';

class ChatsController extends GetxController {

  final ChatRepo _chatRepo = Get.find<ChatRepo>();

  List<ChatModel> chats    = [];
  List<ChatModel> filtered = [];

  bool isLoading = false;
  bool isOffline = false;

  final tabs = ['All', 'Unread', 'Groups', 'Others'];
  int selectedTab = 0;

  bool isSelecting = false;
  Set<String> selectedIds = {};

  // Pinned state is local-only — API does not persist it
  final Map<String, bool> _pinned = {};

  // Batch rooms are joined once after the first successful fetch
  bool _batchRoomsJoined = false;

  @override
  void onInit() {
    super.onInit();
    _fetchChats();
    _registerSocketListeners();
  }

  @override
  void onClose() {
    if (Get.isRegistered<WebSocketService>()) {
      final ws = Get.find<WebSocketService>();
      ws.onBackgroundPrivateMessage = null;
      ws.onBackgroundBatchMessage   = null;
    }
    super.onClose();
  }

  // ─── SOCKET → REFETCH ────────────────────────────────────────────────────
  // Any socket message arrives → re-call the API → render what it returns.
  // The API already returns the correct last_message, time, and unread_count.
  // No manual badge math, no id prefixing, no merge logic needed.

  void _registerSocketListeners() {
    if (!Get.isRegistered<WebSocketService>()) return;
    final ws = Get.find<WebSocketService>();
    ws.onBackgroundPrivateMessage = (_) => _fetchChats(silent: true);
    ws.onBackgroundBatchMessage   = (_) => _fetchChats(silent: true);
  }

  // ─── FETCH ────────────────────────────────────────────────────────────────

  Future<void> _fetchChats({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      update();
    }

    try {
      final response = await _chatRepo.getConversations();

      Map<String, dynamic>? body;
      if (response.body is Map<String, dynamic>) {
        body = response.body;
      } else if (response.body is String) {
        body = jsonDecode(response.body);
      }

      if (response.statusCode == 200 &&
          body != null &&
          body['success'] == true) {

        final List data = body['data'] ?? [];

        chats = data.map<ChatModel>((item) {
          final type = item['type'] as String? ?? '';
          String? avatarUrl;

          if (type == 'private') {
            final user = item['user'] as Map? ?? {};
            final raw  = user['profile_image'] as String?
                ?? user['avatar_url'] as String?;
            if (raw != null && raw.isNotEmpty) {
              avatarUrl = raw.startsWith('http')
                  ? raw
                  : '${ApiConstants.fileBaseUrl}$raw';
            }
            final id = user['id']?.toString() ?? '';
            final lastMsg  = item['last_message'] as String? ?? '';
            final fileUrl  = item['file'] as String? ?? '';
            final fileType = item['file_type'] as String?;
            final preview  = lastMsg.isNotEmpty
                ? lastMsg
                : fileUrl.isNotEmpty
                ? _filePreviewTyped(fileUrl, fileType)
                : '';

            return ChatModel(
              id:          id,
              name:        user['name'] as String? ?? '',
              lastMessage: preview,
              time:        _fmt(item['time'] as String?),
              unreadCount: item['unread_count'] as int? ?? 0,
              isGroup:     false,
              isPinned:    _pinned[id] ?? false,
              avatarUrl:   avatarUrl,
            );
          } else {
            final batch  = item['batch'] as Map? ?? {};
            final rawImg = batch['profile_image'] as String?;
            if (rawImg != null && rawImg.isNotEmpty) {
              avatarUrl = rawImg.startsWith('http')
                  ? rawImg
                  : '${ApiConstants.fileBaseUrl}$rawImg';
            } else {
              try {
                if (Get.isRegistered<UpdatesController>()) {
                  final bid = batch['id']?.toString();
                  final m   = Get.find<UpdatesController>().batches
                      .firstWhereOrNull((b) => b.id.toString() == bid);
                  avatarUrl = m?.profileImage;
                }
              } catch (_) {}
            }
            final id = batch['id']?.toString() ?? '';
            final lastMsg  = item['last_message'] as String? ?? '';
            final fileUrl  = item['file'] as String? ?? '';
            final fileType = item['file_type'] as String?;
            final preview  = lastMsg.isNotEmpty
                ? lastMsg
                : fileUrl.isNotEmpty
                ? _filePreviewTyped(fileUrl, fileType)
                : '';

            return ChatModel(
              id:          id,
              name:        batch['name'] as String? ?? '',
              lastMessage: preview,
              time:        _fmt(item['time'] as String?),
              unreadCount: item['unread_count'] as int? ?? 0,
              isGroup:     true,
              isPinned:    _pinned[id] ?? false,
              avatarUrl:   avatarUrl,
            );
          }
        }).toList();

        // Pinned first, then preserve API order (API returns time desc already)
        chats.sort((a, b) {
          if (a.isPinned && !b.isPinned) return -1;
          if (!a.isPinned && b.isPinned) return 1;
          return 0;
        });

        _applyFilter();
        isOffline = false;

        // After first fetch, join all batch rooms so socket events arrive.
        // Only do this once — repeated joins cause server log spam.
        if (!_batchRoomsJoined) {
          _joinAllBatchRooms();
          _batchRoomsJoined = true;
        }
      }
    } catch (e) {
      log('ChatsController fetch error: $e');
      isOffline = chats.isEmpty;
    }

    isLoading = false;
    update();
  }

  // ─── BATCH ROOM MANAGEMENT ──────────────────────────────────────────────────

  void _joinAllBatchRooms() {
    if (!Get.isRegistered<WebSocketService>()) return;
    final ws = Get.find<WebSocketService>();
    for (final chat in chats) {
      if (chat.isGroup && chat.id.isNotEmpty) {
        final batchId = int.tryParse(chat.id);
        if (batchId != null) ws.joinBatchRoom(batchId);
      }
    }
  }

  // ─── PUBLIC API ───────────────────────────────────────────────────────────

  Future<void> fetchChats()    async => _fetchChats();
  Future<void> silentRefresh() async => _fetchChats(silent: true);

  // Clear badge immediately in UI; next fetch confirms from server
  void markAsRead(String chatId) {
    final i = chats.indexWhere((c) => c.id == chatId);
    if (i != -1) {
      chats[i] = chats[i].copyWith(unreadCount: 0);
      _applyFilter();
      update();
    }
  }

  void togglePin(String chatId) {
    _pinned[chatId] = !(_pinned[chatId] ?? false);
    final i = chats.indexWhere((c) => c.id == chatId);
    if (i != -1) {
      chats[i] = chats[i].copyWith(isPinned: _pinned[chatId]);
      chats.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return 0;
      });
      _applyFilter();
      update();
    }
  }

  // ─── FILTER / SEARCH ──────────────────────────────────────────────────────

  void selectTab(int index) {
    selectedTab = index;
    _applyFilter();
    update();
  }

  void _applyFilter() {
    filtered = List.from(switch (selectedTab) {
      1 => chats.where((c) => c.unreadCount > 0),
      2 => chats.where((c) => c.isGroup),
      3 => chats.where((c) => !c.isGroup),
      _ => chats,
    });
  }

  void search(String query) {
    filtered = query.isEmpty
        ? List.from(chats)
        : chats.where((c) =>
        c.name.toLowerCase().contains(query.toLowerCase())).toList();
    update();
  }

  // ─── SELECTION ────────────────────────────────────────────────────────────

  void enterSelectionMode(String chatId) {
    isSelecting = true;
    selectedIds = {chatId};
    update();
  }

  void exitSelectionMode() {
    isSelecting = false;
    selectedIds = {};
    update();
  }

  void toggleSelection(String chatId) {
    if (selectedIds.contains(chatId)) {
      selectedIds.remove(chatId);
      if (selectedIds.isEmpty) isSelecting = false;
    } else {
      selectedIds.add(chatId);
    }
    update();
  }

  void markSelectedAsRead() {
    for (final id in selectedIds) markAsRead(id);
    exitSelectionMode();
  }

  // ─── MORE OPTIONS ─────────────────────────────────────────────────────────

  void showMoreOptions(BuildContext context, ChatModel chat) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ChatMoreSheet(
        chat: chat,
        onMarkAsRead: () => markAsRead(chat.id),
        onPin:        () => togglePin(chat.id),
      ),
    );
  }

  // ─── TIME FORMAT ──────────────────────────────────────────────────────────

  String _filePreview(String url) {
    const imgs = {'.jpg', '.jpeg', '.png', '.gif', '.webp', '.heic'};
    final ext = '.${url.toLowerCase().split('?').first.split('.').last}';
    return imgs.contains(ext) ? '📷 Photo' : '📄 Document';
  }

  String _filePreviewTyped(String url, String? fileType) {
    if (fileType == 'image') return '📷 Photo';
    if (fileType == 'document') return '📄 Document';
    return _filePreview(url);
  }

  String _fmt(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt        = DateTime.parse(iso).toLocal();
      final now       = DateTime.now();
      final today     = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final day       = DateTime(dt.year, dt.month, dt.day);
      if (day == today) {
        final h = dt.hour > 12
            ? dt.hour - 12
            : (dt.hour == 0 ? 12 : dt.hour);
        final m = dt.minute.toString().padLeft(2, '0');
        return '$h:$m ${dt.hour >= 12 ? "PM" : "AM"}';
      }
      if (day == yesterday) return 'Yesterday';
      const mo = ['','Jan','Feb','Mar','Apr','May','Jun',
        'Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${dt.day} ${mo[dt.month]}';
    } catch (_) {
      return '';
    }
  }
}