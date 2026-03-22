import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constant/api_constant.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/app_cache_service.dart';
import '../../core/services/chat_cache_service.dart';
import '../../data/repositories/auth_repo.dart';
import '../../data/repositories/batch_repo.dart';
import '../../data/repositories/chat_repo.dart';
import '../../data/repositories/student_repo.dart';
import '../../data/repositories/notice_repo.dart';
import '../../data/repositories/reminder_repo.dart';
import '../services/image_cache_manager.dart';
import '../services/websocket_service.dart';

class Init {
  static Future<void> initialize() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    Get.put<SharedPreferences>(prefs, permanent: true);

    Get.put<ApiClient>(
      ApiClient(appBaseUrl: ApiConstants.baseUrl, sharedPreferences: prefs),
      permanent: true,
    );

    Get.lazyPut<AuthService>(() => AuthService(), fenix: true);

    // Cache services — permanent so every screen can access them
    Get.put<AppCacheService>(AppCacheService(prefs), permanent: true);
    Get.put<ChatCacheService>(ChatCacheService(prefs), permanent: true);

    // WebSocketService must be permanent — lazyPut with fenix would destroy
    // and recreate it on navigation, wiping all socket listeners, queued batch
    // room joins, and the connected socket itself.
    Get.put<WebSocketService>(WebSocketService(), permanent: true);

    // Pre-warm image cache manager singleton so it's ready before first image
    ChatImageCacheManager();

    Get.lazyPut<AuthRepo>(
            () => AuthRepo(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.lazyPut<BatchRepo>(
            () => BatchRepo(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.lazyPut<StudentRepo>(
            () => StudentRepo(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.lazyPut<NoticeRepo>(
            () => NoticeRepo(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.lazyPut<ReminderRepo>(
            () => ReminderRepo(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.lazyPut<ChatRepo>(
            () => ChatRepo(apiClient: Get.find<ApiClient>()), fenix: true);
  }
}