import 'package:get/get.dart';
import 'chats_controller.dart';

class ChatsBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: true — ChatsController must NEVER be destroyed while the app
    // is running. If it were lazyPut/fenix, navigating into a chat detail would
    // destroy it, wiping all socket-incremented unread badges and the sorted
    // chat list. On recreation it re-reads from cache and re-syncs from API,
    // resetting everything the socket had already updated.
    Get.put<ChatsController>(ChatsController(), permanent: true);
  }
}