import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/message_model.dart';

// ─── ISOLATE HELPERS ─────────────────────────────────────────────────────────

List<Map<String, dynamic>> _decodeMessages(String raw) {
  final List decoded = jsonDecode(raw) as List;
  return decoded.cast<Map<String, dynamic>>();
}

String _encodeMessages(List<Map<String, dynamic>> data) => jsonEncode(data);

class ChatCacheService extends GetxService {
  static const int maxCached = 60;
  static const String _prefix = 'chat_cache_';

  final SharedPreferences _prefs;
  ChatCacheService(this._prefs);

  // ─── SAVE ─────────────────────────────────────────────────────────────────

  Future<void> save(int batchId, List<MessageModel> messages) async {
    try {
      final toSave = messages.length > maxCached
          ? messages.sublist(messages.length - maxCached)
          : messages;

      final raw = toSave.map(_toJson).toList();
      // Encode on background isolate
      final encoded = await compute(_encodeMessages, raw);
      await _prefs.setString('$_prefix$batchId', encoded);
    } catch (e) {
      log('ChatCacheService save error: $e');
    }
  }

  // ─── LOAD ─────────────────────────────────────────────────────────────────

  Future<List<MessageModel>> load(int batchId) async {
    try {
      final raw = _prefs.getString('$_prefix$batchId');
      if (raw == null || raw.isEmpty) return [];
      // Decode on background isolate
      final maps = await compute(_decodeMessages, raw);
      return maps.map(_fromJson).toList();
    } catch (e) {
      log('ChatCacheService load error: $e');
      return [];
    }
  }

  // ─── CLEAR ────────────────────────────────────────────────────────────────

  Future<void> clear(int batchId) => _prefs.remove('$_prefix$batchId');

  Future<void> clearAll() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
  }

  // ─── SERIALIZATION ────────────────────────────────────────────────────────

  Map<String, dynamic> _toJson(MessageModel m) => {
    'id': m.id,
    'text': m.text,
    'isMine': m.isMine,
    'time': m.time.toIso8601String(),
    'type': m.type.index,
    'status': m.status.index,
    if (m.fileUrl != null) 'fileUrl': m.fileUrl,
    if (m.originalName != null) 'originalName': m.originalName,
    if (m.mediaPath != null) 'mediaPath': m.mediaPath,  // ✅ ADD THIS
    if (m.replyTo != null) 'replyTo': _toJson(m.replyTo!),
  };

  MessageModel _fromJson(Map<String, dynamic> j) => MessageModel(
    id: j['id'] as String,
    text: j['text'] as String? ?? '',
    isMine: j['isMine'] as bool? ?? true,
    time: DateTime.parse(j['time'] as String),
    type: MessageType.values[j['type'] as int? ?? 0],
    status: MessageStatus.values[j['status'] as int? ?? 0],
    fileUrl: j['fileUrl'] as String?,
    originalName: j['originalName'] as String?,
    mediaPath: j['mediaPath'] as String?,  // ✅ ADD THIS
    replyTo: j['replyTo'] != null
        ? _fromJson(j['replyTo'] as Map<String, dynamic>)
        : null,
  );
}