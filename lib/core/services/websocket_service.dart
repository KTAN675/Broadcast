import 'dart:async';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../constant/storage_constant.dart';

class WebSocketService extends GetxService {
  // ─── CONFIG ───────────────────────────────────────────────────────────────
  final String baseUrl = 'https://prelegislative-ungiving-aileen.ngrok-free.dev';

  // ─── STATE ────────────────────────────────────────────────────────────────
  IO.Socket? _socket;
  final RxBool _isConnected = false.obs;
  bool get isConnected => _isConnected.value;

  int? currentUserId;
  String? currentUserRole;

  // ─── RECONNECT ────────────────────────────────────────────────────────────
  // We let socket.io's own built-in reconnection handle all retries.
  // We do NOT run a parallel manual reconnect timer — that was the source
  // of doubled reconnects, socket leaks, and listener duplication.
  bool _intentionalDisconnect = false;

  // ─── PING TIMER ───────────────────────────────────────────────────────────
  // Kept as a single instance, created once, cancelled on dispose.
  Timer? _pingTimer;

  // ─── PENDING BATCH ROOMS ──────────────────────────────────────────────────
  final Set<int> _pendingBatchRooms = {};

  // ─── CALLBACKS ────────────────────────────────────────────────────────────
  // Two-layer callback design (same as before, kept for compatibility):
  //   onPrivateMessage / onBatchMessage  → ChatDetailController (foreground)
  //   onBackgroundPrivateMessage / onBackgroundBatchMessage → ChatsController (list)
  // Both fire for every event. Each controller decides what to do with it.
  Function(Map<String, dynamic>)? onPrivateMessage;
  Function(Map<String, dynamic>)? onTyping;
  Function(Map<String, dynamic>)? onBatchMessage;
  Function(Map<String, dynamic>)? onBackgroundPrivateMessage;
  Function(Map<String, dynamic>)? onBackgroundBatchMessage;
  Function(Map<String, dynamic>)? onMessagesRead;

  // ─── LIFECYCLE ────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _loadUserAndConnect();
  }

  @override
  void onClose() {
    _pingTimer?.cancel();
    _intentionalDisconnect = true;
    _socket?.dispose();
    super.onClose();
  }

  // ─── INIT ─────────────────────────────────────────────────────────────────

  Future<void> _loadUserAndConnect() async {
    final prefs = Get.find<SharedPreferences>();
    final raw = prefs.get(StorageConstants.userId);
    if (raw is int) {
      currentUserId = raw;
    } else if (raw is String) {
      currentUserId = int.tryParse(raw);
    }
    currentUserRole = prefs.getString(StorageConstants.role);
    _connect();
  }

  // ─── CONNECT ──────────────────────────────────────────────────────────────
  //
  // Called ONCE on startup (and again after logout/login via reloadAndReconnect).
  // socket.io's built-in reconnection handles all subsequent reconnects —
  // we never call _connect() again while the socket is alive.
  //
  // forceNew: false — reuse the underlying connection if the URL is the same.
  // This prevents socket leaks when _connect is called after a brief disconnect.
  //
  void _connect() {
    _intentionalDisconnect = false;

    try {
      final prefs = Get.find<SharedPreferences>();
      final token = prefs.getString(StorageConstants.token);

      log('🔄 WebSocket: connecting...');

      _socket = IO.io(
        baseUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(double.infinity) // never give up
            .setReconnectionDelay(1000)
            .setReconnectionDelayMax(8000)
            .setAuth({'token': token})
            .build(),
      );

      _attachListeners();
    } catch (e) {
      log('❌ WebSocket connect error: $e');
    }
  }

  // ─── ATTACH LISTENERS ─────────────────────────────────────────────────────
  //
  // Called ONCE — when the socket is first created.
  // socket.io's built-in reconnection keeps the same socket object alive,
  // so listeners remain attached across reconnects automatically.
  // We never call _attachListeners() more than once.
  //
  void _attachListeners() {
    final socket = _socket!;

    socket.onConnect((_) {
      _isConnected.value = true;
      log('✅ WebSocket connected — id: ${socket.id}');
      _joinUserRoom();
      _rejoinBatchRooms();
      _startPingTimer();
    });

    socket.onDisconnect((reason) {
      _isConnected.value = false;
      log('❌ WebSocket disconnected — reason: $reason');
      _pingTimer?.cancel();
    });

    socket.onConnectError((err) {
      _isConnected.value = false;
      log('⚠️ WebSocket connect error: $err');
    });

    socket.onError((err) {
      log('⚠️ WebSocket error: $err');
    });

    socket.onReconnect((_) {
      _isConnected.value = true;
      log('🔄 WebSocket reconnected');
      _joinUserRoom();
      _rejoinBatchRooms();
      _startPingTimer();
    });

    // ── PRIVATE MESSAGE ──────────────────────────────────────────────────
    socket.on('private_message', (data) {
      try {
        final msg = Map<String, dynamic>.from(data as Map);
        log('📩 private_message: $msg');
        onPrivateMessage?.call(msg);
        onBackgroundPrivateMessage?.call(msg);
      } catch (e) {
        log('❌ private_message parse error: $e');
      }
    });

    // ── BATCH MESSAGE ────────────────────────────────────────────────────
    socket.on('new_batch_message', (data) {
      try {
        final msg = Map<String, dynamic>.from(data as Map);
        log('📩 new_batch_message: $msg');
        onBatchMessage?.call(msg);
        onBackgroundBatchMessage?.call(msg);
      } catch (e) {
        log('❌ new_batch_message parse error: $e');
      }
    });

    // ── TYPING ───────────────────────────────────────────────────────────
    // FIX: server emits { sender_id, is_typing }.
    // Old code read msg['from_user_id'] which was always null.
    socket.on('typing', (data) {
      try {
        final msg = Map<String, dynamic>.from(data as Map);
        log('✏️ typing: $msg');
        onTyping?.call({
          'sender_id': msg['sender_id'],   // FIX: was 'from_user_id'
          'is_typing': msg['is_typing'],
        });
      } catch (e) {
        log('❌ typing parse error: $e');
      }
    });

    socket.on('pong', (_) => log('🏓 pong'));

    socket.on('messages_read', (data) {
      try {
        final msg = Map<String, dynamic>.from(data as Map);
        onMessagesRead?.call(msg);
      } catch (e) {
        log('❌ messages_read parse error: $e');
      }
    });
  }

  // ─── PING TIMER ───────────────────────────────────────────────────────────
  // Single timer, recreated on each connect/reconnect after cancelling old one.
  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (_isConnected.value) {
        _socket?.emit('ping');
        log('🏓 ping sent');
      }
    });
  }

  // ─── ROOM MANAGEMENT ──────────────────────────────────────────────────────

  void _joinUserRoom() {
    if (currentUserId == null) return;
    _socket?.emit('join', {
      'user_id': currentUserId,
      'role': currentUserRole ?? 'student',
    });
    log('✅ Joined user room: $currentUserId ($currentUserRole)');
  }

  void joinBatchRoom(int batchId) {
    _pendingBatchRooms.add(batchId);
    if (!_isConnected.value) {
      log('⏳ Batch room $batchId queued');
      return;
    }
    _socket?.emit('join_batch', {'batch_id': batchId});
    log('✅ Joined batch room: $batchId');
  }

  void leaveBatchRoom(int batchId) {
    _pendingBatchRooms.remove(batchId);
    if (_isConnected.value) {
      _socket?.emit('leave_batch', {'batch_id': batchId});
      log('👋 Left batch room: $batchId');
    }
  }

  void _rejoinBatchRooms() {
    for (final batchId in _pendingBatchRooms) {
      _socket?.emit('join_batch', {'batch_id': batchId});
      log('✅ Re-joined batch room: $batchId');
    }
  }

  // ─── TYPING ───────────────────────────────────────────────────────────────
  // FIX: Flutter was sending 'to_user_id' but server expects 'receiver_id'.
  void sendTyping(int receiverId, bool isTyping) {
    if (!_isConnected.value) return;
    _socket?.emit('typing', {
      'receiver_id': receiverId,   // FIX: was 'to_user_id'
      'sender_id':   currentUserId,
      'is_typing':   isTyping,
    });
  }

  // ─── LOGOUT / LOGIN ───────────────────────────────────────────────────────

  void disconnectAndReset() {
    _intentionalDisconnect = true;
    _pingTimer?.cancel();
    _pingTimer = null;
    _pendingBatchRooms.clear();
    currentUserId = null;
    currentUserRole = null;
    onPrivateMessage = null;
    onTyping = null;
    onBatchMessage = null;
    onBackgroundPrivateMessage = null;
    onBackgroundBatchMessage = null;
    onMessagesRead = null;
    try {
      _socket?.disconnect();
      _socket?.dispose();
    } catch (_) {}
    _socket = null;
    _isConnected.value = false;
    log('🔌 WebSocket disconnected (logout)');
  }

  Future<void> reloadAndReconnect() async {
    disconnectAndReset();
    await _loadUserAndConnect();
    log('🔄 WebSocket reloaded (login)');
  }
}