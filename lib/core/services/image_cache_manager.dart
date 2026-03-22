import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constant/storage_constant.dart';

/// Singleton cache manager for chat images.
/// Handles Bearer auth at the HTTP layer so the cache key is
/// purely the URL — the same image is never downloaded twice
/// regardless of token changes.
class ChatImageCacheManager extends CacheManager with ImageCacheManager {
  static const key = 'chatImageCache';

  static final ChatImageCacheManager _instance = ChatImageCacheManager._();
  factory ChatImageCacheManager() => _instance;

  ChatImageCacheManager._()
      : super(Config(
    key,
    // Keep images for 30 days, max 200 images
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 200,
    fileService: _AuthHttpFileService(),
  ));
}

/// Custom HTTP file service that injects the Bearer token on every request.
/// flutter_cache_manager calls this when the URL is not in disk cache.
class _AuthHttpFileService extends HttpFileService {
  @override
  Future<FileServiceResponse> get(
      String url, {
        Map<String, String>? headers,
      }) {
    // Read fresh token each time — called only on cache miss
    String token = '';
    try {
      token = Get.find<SharedPreferences>()
          .getString(StorageConstants.token) ??
          '';
    } catch (_) {}

    final authHeaders = {
      ...?headers,
      'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true',
    };

    return super.get(url, headers: authHeaders);
  }
}