import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../routes/app_routes.dart';
import '../../constant/storage_constant.dart';
import '../network/api_client.dart';
import '../services/app_cache_service.dart';
import '../services/chat_cache_service.dart';
import '../services/websocket_service.dart';

class AuthService {

  Future<void> logout() async {
    final prefs = Get.find<SharedPreferences>();

    // Clear session credentials first so any in-flight requests fail cleanly
    await prefs.remove(StorageConstants.token);
    await prefs.remove(StorageConstants.refreshToken);
    await prefs.remove(StorageConstants.userId);
    await prefs.remove(StorageConstants.role);
    await prefs.remove(StorageConstants.studentName);

    // Disconnect and reset the WebSocket so it doesn't reconnect with
    // stale credentials, and the next user's login gets a clean socket.
    if (Get.isRegistered<WebSocketService>()) {
      final ws = Get.find<WebSocketService>();
      ws.disconnectAndReset();
    }

    // Clear all cached data so the next user starts fresh
    await Get.find<AppCacheService>().clearAll();
    await Get.find<ChatCacheService>().clearAll();

    Get.find<ApiClient>().updateHeader(null);

    Get.offAllNamed(AppRoutes.walkIn);
  }
}