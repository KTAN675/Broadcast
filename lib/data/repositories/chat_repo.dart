import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../constant/api_constant.dart';
import '../../core/network/api_client.dart';

class ChatRepo {
  final ApiClient apiClient;
  ChatRepo({required this.apiClient});

  // ── CONVERSATIONS LIST ────────────────────────────────────────────────────
  Future<Response> getConversations() async {
    return await apiClient.postData(
      ApiConstants.conversations,
      {},
      contentType: "application/json",
    );
  }

  // ── GROUP CHAT: HISTORY (paginated) ───────────────────────────────────────
  Future<Response> getChatHistory(
      int batchId, {
        int page = 1,
        int limit = 20,
      }) async {
    return await apiClient.postData(
      ApiConstants.chatHistory,
      {
        "batch_id": batchId,
        "page": page,
        "limit": limit,
      },
      contentType: "application/json",
    );
  }

  // ── GROUP CHAT: SEND TEXT ─────────────────────────────────────────────────
  Future<Response> sendMessage(int batchId, String message, {int? replyToId}) async {
    return await apiClient.postData(
      ApiConstants.chatSend,
      {
        "batch_id": batchId,
        "message": message,
        if (replyToId != null) "reply_to_id": replyToId,
      },
      contentType: "application/json",
    );
  }

  // ── PRIVATE CHAT: SEND TEXT ───────────────────────────────────────────────
  Future<Response> sendPrivateMessage(int receiverId, String message, {int? replyToId}) async {
    return await apiClient.postData(
      ApiConstants.privateSend,
      {
        "receiver_id": receiverId,
        "message": message,
        if (replyToId != null) "reply_to_id": replyToId,
      },
      contentType: "application/json",
    );
  }

  // ── PRIVATE CHAT: HISTORY (paginated) ─────────────────────────────────────
  Future<Response> getPrivateChatHistory(
      int otherUserId, {
        int page = 1,
        int limit = 20,
      }) async {
    return await apiClient.postData(
      ApiConstants.privateHistory,
      {
        "other_user_id": otherUserId,
        "page": page,
        "limit": limit,
      },
      contentType: "application/json",
    );
  }

  // ── GROUP FILE UPLOAD ─────────────────────────────────────────────────────
  Future<Response> sendFile({
    required int batchId,
    required String message,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final headers = apiClient.freshHeaders;
      final url = Uri.parse("${ApiConstants.baseUrl}${ApiConstants.chatSend}");

      final request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = headers['Authorization']!;
      request.headers['Accept'] = 'application/json';
      request.headers['ngrok-skip-browser-warning'] = 'true';

      request.fields['batch_id'] = batchId.toString();
      request.fields['message'] = message;

      request.files.add(
        await http.MultipartFile.fromPath('file', filePath, filename: fileName),
      );

      log('====> GROUP file: $fileName → batch $batchId');
      final streamed = await request.send();
      final raw = await http.Response.fromStream(streamed);

      log('====> GROUP file status: ${raw.statusCode}');
      log('====> GROUP file body: ${raw.body}');

      dynamic parsed;
      try {
        parsed = jsonDecode(raw.body);
      } catch (_) {
        parsed = raw.body;
      }

      return Response(
        statusCode: raw.statusCode,
        body: parsed,
        bodyString: raw.body,
      );
    } catch (e) {
      log('====> GROUP file error: $e');
      return Response(statusCode: 1, statusText: e.toString());
    }
  }

  // ── GET MESSAGE PAGE (for reply scroll) ──────────────────────────────────
  Future<Response> getMessagePage({
    required int messageId,
    required String chatType,
    int? batchId,
    int? otherUserId,
  }) async {
    return await apiClient.postData(
      ApiConstants.messagePage,
      {
        'message_id': messageId,
        'chat_type':  chatType,
        if (batchId     != null) 'batch_id':      batchId,
        if (otherUserId != null) 'other_user_id': otherUserId,
      },
      contentType: 'application/json',
    );
  }

  // ── MARK PRIVATE CONVERSATION AS READ ────────────────────────────────────
  // POST /chat/read  { "other_user_id": int }
  // Marks ALL unread messages from other_user_id as read in one call.
  // Call once when the user opens a private chat screen.
  //
  // FIX: Previously restricted to students on the backend (requireRole("student")).
  // The route now accepts both roles, so teachers opening a private chat
  // with a student will also clear the unread count correctly.
  Future<Response> markConversationRead(int otherUserId) async {
    return await apiClient.postData(
      ApiConstants.markRead,
      {"other_user_id": otherUserId},
      contentType: "application/json",
    );
  }

  // ── PRIVATE FILE UPLOAD ───────────────────────────────────────────────────
  Future<Response> sendPrivateFile({
    required int receiverId,
    required String message,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final headers = apiClient.freshHeaders;
      final url = Uri.parse("${ApiConstants.baseUrl}${ApiConstants.privateSend}");

      final request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = headers['Authorization']!;
      request.headers['Accept'] = 'application/json';
      request.headers['ngrok-skip-browser-warning'] = 'true';

      request.fields['receiver_id'] = receiverId.toString();
      request.fields['message'] = message;

      request.files.add(
        await http.MultipartFile.fromPath('file', filePath, filename: fileName),
      );

      log('====> PRIVATE file: $fileName → user $receiverId');
      final streamed = await request.send();
      final raw = await http.Response.fromStream(streamed);

      log('====> PRIVATE file status: ${raw.statusCode}');
      log('====> PRIVATE file body: ${raw.body}');

      dynamic parsed;
      try {
        parsed = jsonDecode(raw.body);
      } catch (_) {
        parsed = raw.body;
      }

      return Response(
        statusCode: raw.statusCode,
        body: parsed,
        bodyString: raw.body,
      );
    } catch (e) {
      log('====> PRIVATE file error: $e');
      return Response(statusCode: 1, statusText: e.toString());
    }
  }


  // CHAT MEDIA
  Future<Response> getChatMedia({
    required String chatType,
    int? batchId,
    int? otherUserId,
    int page  = 1,
    int limit = 30,
  }) async {
    return await apiClient.postData(
      ApiConstants.chatMedia,
      {
        'chat_type': chatType,
        'page':      page,
        'limit':     limit,
        if (batchId     != null) 'batch_id':      batchId,
        if (otherUserId != null) 'other_user_id': otherUserId,
      },
      contentType: 'application/json',
    );
  }

  // SUBMIT REPORT
  Future<Response> submitReport({
    required int    reportedId,
    required String reportedRole,
    String? reason,
  }) async {
    return await apiClient.postData(
      ApiConstants.submitReport,
      {
        'reported_id':   reportedId,
        'reported_role': reportedRole,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
      contentType: 'application/json',
    );
  }
}