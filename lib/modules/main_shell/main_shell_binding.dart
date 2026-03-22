import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constant/storage_constant.dart';
import '../main_shell/main_shell_controller.dart';
import '../settings/settings_controller.dart';
import '../updates/updates_controller.dart';
import '../communities/communities_controller.dart';
import '../chats/chats_controller.dart';

class MainShellBinding extends Bindings {
  @override
  void dependencies() {

    final prefs = Get.find<SharedPreferences>();
    final role  = prefs.getString(StorageConstants.role) ?? "student";

    log("MainShellBinding → role: $role");

    Get.put(MainShellController());
    Get.put(SettingsController());

    // permanent: true on ChatsController is critical.
    // Without it GetX's smart manager can dispose and recreate the controller
    // silently. When that happens the new instance re-registers socket listeners
    // but GetBuilder<ChatsController> in ChatsView is still bound to the OLD
    // (now dead) instance — so update() calls never reach the UI and the list
    // appears frozen until a manual pull-to-refresh.
    Get.put(UpdatesController());
    Get.put(CommunitiesController());
    Get.put<ChatsController>(ChatsController(), permanent: true);
  }
}