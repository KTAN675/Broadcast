import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constant/storage_constant.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    _navigateNext();
  }

  void _navigateNext() async {

    await Future.delayed(const Duration(seconds: 2));

    final prefs = Get.find<SharedPreferences>();

    final token        = prefs.getString(StorageConstants.token);
    final refreshToken = prefs.getString(StorageConstants.refreshToken);
    final userId       = prefs.getString(StorageConstants.userId);

    // Both access token AND refresh token must exist to be considered logged in.
    // On reinstall (or cleared app data), SharedPreferences is wiped so both
    // will be null → go to login. If only accessToken exists with no refresh
    // token, treat as a stale/invalid session → go to login.
    final isLoggedIn = token != null && token.isNotEmpty &&
        refreshToken != null && refreshToken.isNotEmpty &&
        userId != null;

    if (isLoggedIn) {

      /// Already logged in
      Get.offAllNamed(AppRoutes.mainShell);

    } else {

      // Clean up any leftover partial state
      await prefs.remove(StorageConstants.token);
      await prefs.remove(StorageConstants.userId);
      await prefs.remove(StorageConstants.role);
      await prefs.remove(StorageConstants.studentName);

      /// New user / logged out
      Get.offAllNamed(AppRoutes.onboarding);

    }
  }
}