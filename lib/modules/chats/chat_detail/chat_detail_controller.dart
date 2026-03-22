import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../constant/storage_constant.dart';
import '../../../core/services/websocket_service.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/repositories/chat_repo.dart';
import '../../chats/chats_controller.dart';

class ChatDetailController extends GetxController with WidgetsBindingObserver {
  final ChatModel chat;
  ChatDetailController(this.chat);

  final ChatRepo _chatRepo = Get.find<ChatRepo>();
  final WebSocketService _ws = Get.find<WebSocketService>();

  // ─── CURRENT USER ─────────────────────────────────────────────────────────
  int? _myId;
  String? _myRole;

  bool get _isPrivate => !chat.isGroup;
  bool get isPrivate  => _isPrivate;
  // Strip the "p_" or "b_" prefix that ChatsController adds to avoid
  // id collisions between private and batch chats (they share number space).
  // The API always needs the raw numeric id.
  int get _targetId {
    final raw = chat.id.startsWith('p_') || chat.id.startsWith('b_')
        ? chat.id.substring(2)
        : chat.id;
    return int.tryParse(raw) ?? 0;
  }

  bool get isTeacher => _myRole == 'teacher';
  bool get isStudent => _myRole == 'student';

  // Students: private only. Teachers: both.
  bool get canSendMessages => isTeacher || (isStudent && _isPrivate);

  // ─── MESSAGE STATE ────────────────────────────────────────────────────────
  List<MessageModel> messages = [];
  MessageModel? replyingTo;

  // ─── LOAD STATE ───────────────────────────────────────────────────────────
  bool isLoadingInitial = false;
  bool isLoadingMore    = false;
  bool isSyncing        = false;
  bool isOffline        = false;
  bool hasMoreMessages  = true;

  // ─── TYPING ───────────────────────────────────────────────────────────────
  bool _otherTyping = false;
  bool get otherUserTyping => _otherTyping;
  Timer? _typingClearTimer;
  Timer? _typingDebounce;

  // ─── PAGINATION ───────────────────────────────────────────────────────────
  static const int _pageSize = 20;
  int  _page         = 1;
  bool _loadMoreLock = false;

  // ─── SCROLL / INPUT ───────────────────────────────────────────────────────
  final scrollController = ScrollController();
  final textController   = TextEditingController();

  // ─── FILE CACHE ───────────────────────────────────────────────────────────
  final Map<String, String> _dlCache    = {};
  final Map<String, bool>   _dlActive   = {};

  // ─── REPLY SCROLL ────────────────────────────────────────────────────────
  final Map<String, GlobalKey> messageKeys = {};
  String? highlightedMessageId;

  GlobalKey keyForMessage(String id) =>
      messageKeys.putIfAbsent(id, () => GlobalKey());

  Future<void> scrollToMessage(String targetId) async {
    final msgId = int.tryParse(targetId);
    if (msgId == null) return;

    // Step 1: already rendered — just scroll
    if (_scrollToRendered(targetId)) return;

    // Step 2: ask backend which page this message is on
    try {
      final res = await _chatRepo.getMessagePage(
        messageId:   msgId,
        chatType:    _isPrivate ? 'private' : 'batch',
        batchId:     _isPrivate ? null : _targetId,
        otherUserId: _isPrivate ? _targetId : null,
      );
      final body = _parseBody(res.body);
      if (res.statusCode != 200 || body?['success'] != true) return;

      final targetPage = (body!['page'] as num).toInt();

      // Step 3: load pages until we reach the target page
      while (_page < targetPage && hasMoreMessages) {
        await _loadMore();
        // Wait two frames: one for update(), one for the ListView to rebuild
        final c = Completer<void>();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          WidgetsBinding.instance.addPostFrameCallback((_) => c.complete());
        });
        await c.future;
      }
    } catch (e) {
      log('scrollToMessage fetch page error: $e');
    }

    // Step 4: CRITICAL — the list uses reverse:true + ListView.builder (lazy).
    // Items far from the viewport are never built even after _loadMore().
    // We must jump the scroll position near the item first so the builder
    // creates its widget, giving the GlobalKey a real context.
    _jumpToApproximate(targetId);

    // Step 5: Wait two frames for the jump + widget build to complete
    final c2 = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => c2.complete());
    });
    await c2.future;

    // Step 6: Now the item is in the viewport — do the precise ensureVisible
    if (_scrollToRendered(targetId)) return;

    // Step 7: Fallback — a few more retries for slow renders
    for (int i = 0; i < 8; i++) {
      await Future.delayed(const Duration(milliseconds: 60));
      if (_scrollToRendered(targetId)) return;
    }
  }

  /// Jumps the ScrollController to the approximate scroll position of [targetId].
  ///
  /// The list is `reverse:true`, so index 0 in chatItems = newest = offset 0.
  /// Older messages are at higher chatItems indices = higher scroll offsets.
  /// Jumping there forces ListView.builder to build those items.
  void _jumpToApproximate(String targetId) {
    if (!scrollController.hasClients) return;

    final items = chatItems;
    int targetIndex = -1;
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item is MessageModel && item.id == targetId) {
        targetIndex = i;
        break;
      }
    }
    if (targetIndex < 0) return;

    // In the reversed ListView: item at chatItems[N] is at list index (total-1-N).
    // Scroll offset grows with list index (older messages = larger offset).
    final totalItems = items.length + 1; // +1 for _TopIndicator
    final listIndex  = totalItems - 1 - targetIndex;

    // Estimate offset using average message height (~72px)
    const double estimatedItemHeight = 72.0;
    final estimatedOffset = listIndex * estimatedItemHeight;
    final maxOffset = scrollController.position.maxScrollExtent;
    final clampedOffset = estimatedOffset.clamp(0.0, maxOffset);

    scrollController.jumpTo(clampedOffset);
  }

  /// Scrolls to message if its key is currently rendered. Returns true if found.
  bool _scrollToRendered(String targetId) {
    final key = messageKeys[targetId];
    if (key?.currentContext == null) return false;

    Scrollable.ensureVisible(
      key!.currentContext!,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      alignment: 0.5,
    );

    highlightedMessageId = targetId;
    update();
    Future.delayed(const Duration(milliseconds: 1500), () {
      highlightedMessageId = null;
      update();
    });
    return true;
  }

  // ─── LIFECYCLE ────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    scrollController.addListener(_onScroll);
    if (_isPrivate) textController.addListener(_onTextChanged);

    _loadMe();
    _openChat();
    _setupSocket();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    scrollController.removeListener(_onScroll);
    if (_isPrivate) textController.removeListener(_onTextChanged);

    // Release socket callbacks so they don't fire into a dead controller
    _ws.onPrivateMessage = null;
    _ws.onTyping         = null;
    _ws.onBatchMessage   = null;
    _ws.onMessagesRead   = null;

    // Do NOT leave the batch room here.
    // ChatsController joins all batch rooms on startup and keeps them
    // permanently so new_batch_message events arrive even on the chat list.
    // Leaving here was the reason batch badges stopped working after
    // visiting a batch chat once.

    // Clear messages immediately to prevent glimpse when next chat opens
    messages = [];

    textController.dispose();
    scrollController.dispose();
    _typingClearTimer?.cancel();
    _typingDebounce?.cancel();
    super.onClose();
  }

  // ─── SOCKET SETUP ─────────────────────────────────────────────────────────

  void _setupSocket() {
    if (_isPrivate) {
      _ws.onPrivateMessage = _onPrivateMessage;
      _ws.onTyping         = _onTyping;
      _ws.onMessagesRead   = _onMessagesRead;
    } else {
      _ws.joinBatchRoom(_targetId);
      _ws.onBatchMessage = _onBatchMessage;
    }
  }

  // ─── INCOMING: PRIVATE ────────────────────────────────────────────────────

  void _onPrivateMessage(Map<String, dynamic> data) {
    if (!_isPrivate) return;

    try {
      // Drop our own sender echo — we already inserted the optimistic bubble
      if (data['is_mine'] == true) return;

      // ── CONVERSATION FILTER ──────────────────────────────────────────────
      // When both user IDs are equal (edge case: teacher.id == student.id),
      // conversation_key is "N_N" and doesn't distinguish sides, so we fall
      // back to sender_role / receiver_role comparison instead.
      final convKey = data['conversation_key'] as String?;

      if (convKey != null && _myId != _targetId) {
        // Normal case: IDs are different — conversation_key is reliable
        final expected = ([_myId!, _targetId]..sort()).join('_');
        if (convKey != expected) return;
      } else {
        // Same-ID edge case OR no convKey: verify via sender/receiver fields
        final fromId   = _toInt(data['sender_id']);
        final toId     = _toInt(data['receiver_id']);
        final fromRole = data['sender_role']   as String?;
        final toRole   = data['receiver_role'] as String?;

        // Message must be TO me (matching id AND role)
        if (toId != _myId || toRole != _myRole) return;
        // And FROM the person I have open (same id but different role)
        if (fromId != _targetId || fromRole == _myRole) return;
      }

      _insertIncoming(data);

      // Mark as read immediately — user is looking at this chat
      _markAllRead();

      // Notify list controller (update preview, no badge increment)
    } catch (e) {
      log('_onPrivateMessage error: $e');
    }
  }

  // ─── INCOMING: BATCH ──────────────────────────────────────────────────────

  void _onBatchMessage(Map<String, dynamic> data) {
    if (_isPrivate) return;

    try {
      if (data['is_mine'] == true) return;

      _insertIncoming(data);

      // Mark read locally (clears badge in list) and tell the server
      // (inserts message_reads row for this user) so the next getConversations
      // call returns unread_count:0 for this batch.
      _markAllRead();
      // Re-sync silently so the new message gets a message_reads entry in DB
      _syncFromServer();
    } catch (e) {
      log('_onBatchMessage error: $e');
    }
  }

  // ─── INSERT INCOMING MESSAGE ───────────────────────────────────────────────

  void _insertIncoming(Map<String, dynamic> raw) {
    final enriched = Map<String, dynamic>.from(raw);
    enriched['is_mine']   = false;
    enriched['createdAt'] ??= raw['timestamp'] ?? DateTime.now().toIso8601String();
    enriched['id']        ??= 'tmp_${DateTime.now().millisecondsSinceEpoch}';

    final msg = MessageModel.fromJson(enriched);

    // Dedup by real DB ID
    if (!_isTempId(msg.id) && messages.any((m) => m.id == msg.id && !_isTempId(m.id))) {
      return;
    }

    messages.add(msg);
    update();

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut);
      }
    });
  }

  // ─── TYPING ───────────────────────────────────────────────────────────────

  void _onTyping(Map<String, dynamic> data) {
    if (!_isPrivate) return;
    try {
      final from       = _toInt(data['sender_id']);
      final senderRole = data['sender_role'] as String?;
      final typing     = data['is_typing'] == true || data['is_typing'] == 1;

      if (from == null) return;
      if (from != _targetId) return;

      // Same-id edge case: if ids match but the sender is the same role as me,
      // it's my own echo — drop it.
      if (from == _myId && senderRole == _myRole) return;

      _otherTyping = typing;
      update();

      _typingClearTimer?.cancel();
      if (typing) {
        _typingClearTimer = Timer(const Duration(seconds: 4), () {
          _otherTyping = false;
          update();
        });
      }
    } catch (e) {
      log('_onTyping error: $e');
    }
  }

  // ─── MESSAGES READ → BLUE TICKS ───────────────────────────────────────────

  void _onMessagesRead(Map<String, dynamic> data) {
    if (!_isPrivate) return;
    try {
      final readerId   = _toInt(data['reader_id']);
      final readerRole = data['reader_role'] as String?;

      if (readerId == null) return;
      if (readerId != _targetId) return;
      // Same-id guard: if reader is same id AND same role → it's ourselves
      if (readerId == _myId && readerRole == _myRole) return;

      bool changed = false;
      for (int i = 0; i < messages.length; i++) {
        if (messages[i].isMine && messages[i].status != MessageStatus.read) {
          messages[i] = messages[i].copyWith(status: MessageStatus.read);
          changed = true;
        }
      }
      if (changed) update();
    } catch (e) {
      log('_onMessagesRead error: $e');
    }
  }

  void _onTextChanged() {
    if (!_isPrivate || !_ws.isConnected) return;
    _typingDebounce?.cancel();
    _ws.sendTyping(_targetId, textController.text.isNotEmpty);
    _typingDebounce = Timer(const Duration(milliseconds: 1500), () {
      _ws.sendTyping(_targetId, false);
    });
  }

  @override
  void didChangeMetrics() {
    final inset =
        WidgetsBinding.instance.platformDispatcher.views.first.viewInsets.bottom;
    if (inset > 100) _scrollToBottomInstant();
  }

  // ─── LOAD USER ────────────────────────────────────────────────────────────

  void _loadMe() {
    final prefs = Get.find<SharedPreferences>();
    final raw = prefs.get(StorageConstants.userId);
    if (raw is int)         _myId = raw;
    else if (raw is String) _myId = int.tryParse(raw);
    _myRole = prefs.getString(StorageConstants.role);
    log('ChatDetail: me=$_myId role=$_myRole isPrivate=$_isPrivate target=$_targetId');
  }

  // ─── OPEN CHAT ────────────────────────────────────────────────────────────

  Future<void> _openChat() async {
    isLoadingInitial = true;
    messages = [];
    update();
    await _syncFromServer();
    isLoadingInitial = false;
    update();
    _jumpBottom();
  }

  // ─── SYNC FROM SERVER ─────────────────────────────────────────────────────

  Future<void> _syncFromServer() async {
    isSyncing = true;
    isOffline = false;
    update();

    try {
      final res = _isPrivate
          ? await _chatRepo.getPrivateChatHistory(_targetId, page: 1, limit: _pageSize)
          : await _chatRepo.getChatHistory(_targetId, page: 1, limit: _pageSize);

      final body = _parseBody(res.body);

      if (res.statusCode == 200 && body?['success'] == true) {
        final List raw = body!['data'] ?? [];
        final fresh = raw
            .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
            .toList()
            .reversed
            .toList();

        final wasAtBottom = _isAtBottom();

        _mergeMessages(fresh);
        hasMoreMessages = raw.length >= _pageSize;
        _page = 1;

        _markAllRead();
        await _restoreDlCache();

        if (wasAtBottom) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottomInstant());
        }
      } else {
        if (messages.isEmpty) isOffline = true;
      }
    } catch (e) {
      log('_syncFromServer error: $e');
      if (messages.isEmpty) isOffline = true;
    }

    isSyncing = false;
    update();
  }

  void _mergeMessages(List<MessageModel> fresh) {
    if (fresh.isEmpty) return;
    final serverIds  = fresh.map((m) => m.id).toSet();
    final optimistic = messages.where((m) => _isTempId(m.id) && !serverIds.contains(m.id)).toList();
    messages = [...fresh, ...optimistic];
    update();
  }

  bool _isTempId(String id) {
    final n = int.tryParse(id);
    return n != null && n > 9_999_999_999;
  }

  // ─── LOAD MORE (pagination) ───────────────────────────────────────────────

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 80 &&
        hasMoreMessages && !_loadMoreLock && !isLoadingInitial) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loadMoreLock || !hasMoreMessages) return;
    _loadMoreLock = true;
    isLoadingMore  = true;
    _page++;
    update();

    try {
      final res = _isPrivate
          ? await _chatRepo.getPrivateChatHistory(_targetId, page: _page, limit: _pageSize)
          : await _chatRepo.getChatHistory(_targetId, page: _page, limit: _pageSize);

      final body = _parseBody(res.body);

      if (res.statusCode == 200 && body?['success'] == true) {
        final List raw = body!['data'] ?? [];
        if (raw.isEmpty) {
          hasMoreMessages = false;
        } else {
          final older = raw
              .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
              .toList()
              .reversed
              .toList();
          final existingIds = messages.map((m) => m.id).toSet();
          final newOnes = older.where((m) => !existingIds.contains(m.id)).toList();
          if (newOnes.isNotEmpty) {
            messages = [...newOnes, ...messages];
            hasMoreMessages = raw.length >= _pageSize;
          } else {
            hasMoreMessages = false;
          }
        }
      } else {
        _page--;
      }
    } catch (e) {
      log('_loadMore error: $e');
      _page--;
    }

    isLoadingMore  = false;
    _loadMoreLock  = false;
    update();
  }

  Future<void> retrySync() async {
    isOffline = false;
    update();
    await _syncFromServer();
  }

  // ─── MARK READ ────────────────────────────────────────────────────────────

  void _markAllRead() {
    // Clear badge in chat list
    if (Get.isRegistered<ChatsController>()) {
      Get.find<ChatsController>().markAsRead(chat.id);
    }

    // For private chats: tell the server to mark all incoming as read
    if (!_isPrivate) return;
    final _rawId = chat.id.startsWith('p_') || chat.id.startsWith('b_') ? chat.id.substring(2) : chat.id;
    final otherId = int.tryParse(_rawId);
    if (otherId == null) return;
    _chatRepo.markConversationRead(otherId).catchError((e) {
      log('markConversationRead error: $e');
    });
  }

  // ─── SCROLL ───────────────────────────────────────────────────────────────

  void _jumpBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) scrollController.jumpTo(0);
    });
  }

  bool _isAtBottom() {
    if (!scrollController.hasClients) return true;
    return scrollController.position.pixels <= 80;
  }

  void _scrollToBottom() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(0,
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _scrollToBottomInstant() {
    if (!scrollController.hasClients) return;
    scrollController.jumpTo(0);
  }

  // ─── REPLY ────────────────────────────────────────────────────────────────

  void setReply(MessageModel msg)  { replyingTo = msg; update(); }
  void clearReply()                { replyingTo = null; update(); }

  // ─── FAILED / RETRY ───────────────────────────────────────────────────────

  void _markFailed(String tempId) {
    final i = messages.indexWhere((m) => m.id == tempId);
    if (i == -1) return;
    messages[i] = messages[i].copyWith(status: MessageStatus.failed);
    update();
  }

  Future<void> retryMessage(MessageModel failed) async {
    messages.removeWhere((m) => m.id == failed.id);
    update();
    switch (failed.type) {
      case MessageType.text:
        textController.text = failed.text;
        await sendMessage();
        break;
      case MessageType.image:
        if (failed.mediaPath != null) {
          failed.text.isNotEmpty
              ? await sendImageWithCaption(failed.mediaPath!, failed.text)
              : await sendImage(failed.mediaPath!);
        }
        break;
      case MessageType.file:
        if (failed.mediaPath != null && failed.originalName != null) {
          await sendFile(failed.mediaPath!, failed.originalName!);
        }
        break;
      default:
        break;
    }
  }

  // ─── SEND TEXT ────────────────────────────────────────────────────────────

  Future<void> sendMessage() async {
    if (!canSendMessages) return;
    final text = textController.text.trim();
    if (text.isEmpty) return;

    final tempId     = DateTime.now().millisecondsSinceEpoch.toString();
    final savedReply = replyingTo;
    final replyId    = int.tryParse(savedReply?.id ?? '');

    messages.add(MessageModel(
      id: tempId, text: text, isMine: true, time: DateTime.now(),
      status: MessageStatus.sent, replyTo: savedReply,
    ));

    textController.clear();
    replyingTo = null;
    update();
    _scrollToBottom();

    try {
      final res = _isPrivate
          ? await _chatRepo.sendPrivateMessage(_targetId, text, replyToId: replyId)
          : await _chatRepo.sendMessage(_targetId, text, replyToId: replyId);

      dynamic body = res.body;
      if (body is String) { try { body = jsonDecode(body); } catch (_) {} }

      if (res.statusCode == 200 && body?['success'] == true) {
        final raw = body['data'];
        final json = raw is List
            ? (raw.isNotEmpty ? raw.first : null)
            : raw is Map<String, dynamic> ? raw : null;
        if (json != null) {
          final real = MessageModel.fromJson(json).copyWith(status: MessageStatus.delivered);
          final realWithReply = savedReply != null
              ? MessageModel(
            id: real.id, text: real.text, isMine: real.isMine,
            time: real.time, type: real.type, status: real.status,
            fileUrl: real.fileUrl, originalName: real.originalName,
            senderName: real.senderName, replyTo: savedReply,
          )
              : real;
          final i = messages.indexWhere((m) => m.id == tempId);
          if (i != -1) messages[i] = realWithReply;
          update();
        }
      } else {
        _markFailed(tempId);
      }
    } catch (e) {
      log('sendMessage error: $e');
      _markFailed(tempId);
    }

  }

  // ─── SEND IMAGE ───────────────────────────────────────────────────────────

  Future<void> sendImage(String path) async {
    if (!canSendMessages) return;
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    messages.add(MessageModel(
      id: tempId, text: '', isMine: true, time: DateTime.now(),
      type: MessageType.image, status: MessageStatus.sent, mediaPath: path,
    ));
    if (Get.isRegistered<ChatsController>()) {
    }
    update();
    _scrollToBottom();
    await _uploadAndReplace(tempId, path, path.split('/').last, caption: '');
  }

  Future<void> sendImageWithCaption(String path, String caption) async {
    if (!canSendMessages) return;
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    messages.add(MessageModel(
      id: tempId, text: caption, isMine: true, time: DateTime.now(),
      type: MessageType.image, status: MessageStatus.sent, mediaPath: path,
    ));
    if (Get.isRegistered<ChatsController>()) {
    }
    update();
    _scrollToBottom();
    await _uploadAndReplace(tempId, path, path.split('/').last, caption: caption);
  }

  // ─── SEND FILE ────────────────────────────────────────────────────────────

  Future<void> sendFile(String path, String name) async {
    if (!canSendMessages) return;
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    messages.add(MessageModel(
      id: tempId, text: name, isMine: true, time: DateTime.now(),
      type: MessageType.file, status: MessageStatus.sent,
      mediaPath: path, originalName: name,
    ));
    _dlCache['local:$path'] = path;
    if (Get.isRegistered<ChatsController>()) {
    }
    update();
    _scrollToBottom();
    await _uploadAndReplace(tempId, path, name, caption: name);
  }

  Future<void> sendImages(List<String> paths) async {
    for (final p in paths) {
      await sendImage(p);
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  // ─── UPLOAD HELPER ────────────────────────────────────────────────────────

  Future<void> _uploadAndReplace(
      String tempId,
      String filePath,
      String fileName, {
        required String caption,
      }) async {
    try {
      final res = _isPrivate
          ? await _chatRepo.sendPrivateFile(
          receiverId: _targetId, message: caption,
          filePath: filePath, fileName: fileName)
          : await _chatRepo.sendFile(
          batchId: _targetId, message: caption,
          filePath: filePath, fileName: fileName);

      dynamic body = res.body;
      if (body is String) { try { body = jsonDecode(body); } catch (_) {} }

      final i = messages.indexWhere((m) => m.id == tempId);
      if (i == -1) return;

      if (res.statusCode == 200 && body?['success'] == true) {
        final raw = body['data'];
        final json = raw is List
            ? (raw.isNotEmpty ? raw.first : null)
            : raw is Map<String, dynamic> ? raw : null;
        if (json != null) {
          messages[i] = MessageModel.fromJson(json);
          update();
        }
      } else {
        _markFailed(tempId);
      }
    } catch (e) {
      log('_uploadAndReplace error: $e');
      _markFailed(tempId);
    }
  }

  // ─── DOWNLOAD / OPEN ──────────────────────────────────────────────────────

  bool isDownloading(String url) => _dlActive[url] == true;
  String? localPath(String url)  => _dlCache[url];

  Future<void> downloadAndOpen(String url, String fileName) async {
    if (_dlActive[url] == true) return;

    final cached = _dlCache[url];
    if (cached != null && await File(cached).exists()) {
      await _openFile(cached);
      return;
    }

    _dlActive[url] = true;
    update();

    try {
      final savePath = await _cachePath(fileName);
      if (await File(savePath).exists()) {
        _dlCache[url]  = savePath;
        _dlActive[url] = false;
        update();
        await _openFile(savePath);
        return;
      }

      final token = Get.find<SharedPreferences>().getString(StorageConstants.token) ?? '';
      final res   = await http.get(Uri.parse(url), headers: {
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      });

      if (res.statusCode == 200) {
        await File(savePath).writeAsBytes(res.bodyBytes);
        _dlCache[url]  = savePath;
        _dlActive[url] = false;
        update();
        await _openFile(savePath);
      } else {
        _dlActive[url] = false;
        update();
      }
    } catch (e) {
      log('downloadAndOpen error: $e');
      _dlActive[url] = false;
      update();
    }
  }

  Future<void> openLocalFile(String path) => _openFile(path);

  Future<void> _openFile(String path) async {
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done) log('openFile error: ${result.message}');
  }

  Future<String> _cachePath(String fileName) async {
    final dir      = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${dir.path}/chat_files');
    if (!await cacheDir.exists()) await cacheDir.create(recursive: true);
    return '${cacheDir.path}/$fileName';
  }

  Future<void> _restoreDlCache() async {
    for (final msg in messages) {
      if (msg.type == MessageType.file && msg.fileUrl != null) {
        final name = msg.originalName ??
            Uri.decodeComponent(msg.fileUrl!.split('/').last.split('?').first);
        final path = await _cachePath(name);
        if (await File(path).exists()) _dlCache[msg.fileUrl!] = path;
      }
    }
  }

  // ─── IMAGE GALLERY ────────────────────────────────────────────────────────

  List<String> get allImagePaths => messages
      .where((m) => m.type == MessageType.image)
      .map((m) => m.mediaPath ?? m.fileUrl ?? '')
      .where((p) => p.isNotEmpty)
      .toList();

  int imageIndexOf(String path) => allImagePaths.indexWhere((p) => p == path);

  // ─── CHAT ITEMS (messages + date separators) ──────────────────────────────

  List<dynamic> get chatItems {
    final items = <dynamic>[];
    String? lastDate;
    for (final msg in messages) {
      final label = _dateLabel(msg.time);
      if (label != lastDate) { items.add(label); lastDate = label; }
      items.add(msg);
    }
    return items;
  }

  String _dateLabel(DateTime d) {
    final now       = DateTime.now();
    final today     = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target    = DateTime(d.year, d.month, d.day);
    if (target == today)     return 'Today';
    if (target == yesterday) return 'Yesterday';
    return '${d.day} ${_monthName(d.month)} ${d.year}';
  }

  String _monthName(int m) =>
      ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];

  // ─── HELPERS ──────────────────────────────────────────────────────────────

  Map<String, dynamic>? _parseBody(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is String) {
      try { return jsonDecode(raw) as Map<String, dynamic>; } catch (_) {}
    }
    return null;
  }

  int? _toInt(dynamic v) {
    if (v is int)    return v;
    if (v is double) return v.toInt();
    if (v is num)    return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}