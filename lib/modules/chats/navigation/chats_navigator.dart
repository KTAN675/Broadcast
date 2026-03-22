import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../data/models/chat_model.dart';
import '../chats_controller.dart';
import '../chats_view.dart';
import '../chat_detail/chat_detail_view.dart';
import '../chat_detail/chat_detail_controller.dart';
import '../chat_detail/contact_info/contact_info_controller.dart';
import '../chat_detail/contact_info/contact_info_view.dart';
import '../chat_detail/widgets/image_preview_screen.dart';
import '../chat_media/chat_media_controller.dart' show ChatMediaController;
import '../chat_media/chat_media_view.dart';
import '../../main_shell/main_shell_controller.dart';

class ChatsNavigator extends StatelessWidget {
  const ChatsNavigator({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      observers: [_NavBarObserver()],
      onGenerateInitialRoutes: (navigator, initialRoute) => [
        MaterialPageRoute(
          builder: (_) => const ChatsView(),
          settings: const RouteSettings(name: AppRoutes.chats),
        ),
      ],
      onGenerateRoute: (settings) {
        Widget page;

        switch (settings.name) {

          case AppRoutes.chats:
            page = const ChatsView();
            break;

          case AppRoutes.chatDetail:
            final chat = settings.arguments as ChatModel;
            // Only delete ChatDetailController if one exists
            if (Get.isRegistered<ChatDetailController>()) {
              Get.delete<ChatDetailController>(force: true);
            }
            // IMPORTANT: do NOT delete ContactInfoController here.
            // When a teacher taps a batch from contact info, we push chatDetail
            // on top of contactInfo. The ContactInfoController must stay alive
            // so when the user pops back, the contact info page still works.
            Get.put(ChatDetailController(chat));
            page = const ChatDetailView();
            break;

          case AppRoutes.contactInfo:
            final chat = settings.arguments as ChatModel;
            if (Get.isRegistered<ContactInfoController>()) {
              Get.delete<ContactInfoController>(force: true);
            }
            Get.put(ContactInfoController(chat), permanent: false);
            // Also register as fenix so it survives being popped off
            // and back to (e.g. tapping a batch from contact info then back)
            page = const ContactInfoView();
            break;

          case AppRoutes.imagePreview:
            final args =
            settings.arguments as Map<String, dynamic>;
            page = ImagePreviewScreen(
              imagePaths: args['imagePaths'] as List<String>,
              initialIndex: args['initialIndex'] as int,
              senderName: args['senderName'] as String,
              time: args['time'] as String,
            );
            break;

          case AppRoutes.chatMediaGallery:
            final chat = settings.arguments as ChatModel;
            if (Get.isRegistered<ChatMediaController>()) {
              Get.delete<ChatMediaController>(force: true);
            }
            Get.put(ChatMediaController(chat));
            page = const ChatMediaView();
            break;

          default:
            page = const ChatsView();
        }

        return MaterialPageRoute(
          builder: (_) => page,
          settings: settings,
        );
      },
    );
  }
}

class _NavBarObserver extends NavigatorObserver {

  MainShellController? get _shell =>
      Get.isRegistered<MainShellController>()
          ? Get.find<MainShellController>()
          : null;

  ChatsController? get _chats =>
      Get.isRegistered<ChatsController>()
          ? Get.find<ChatsController>()
          : null;

  @override
  void didPush(Route route, Route? previousRoute) {

    final name = route.settings.name;

    if (name == AppRoutes.chatDetail ||
        name == AppRoutes.contactInfo ||
        name == AppRoutes.imagePreview ||
        name == AppRoutes.chatMediaGallery) {

      _shell?.hideNavBar();
    }
  }

  @override
  void didPop(Route route, Route? previousRoute) {

    final prevName = previousRoute?.settings.name;

    // When popping back to the chat list, just show the nav bar.
    // The socket listeners on ChatsController keep the list live in real time.
    // No API call needed here — calling silentRefresh() was racing the
    // socket-updated state and overwriting it with stale API data.
    if (prevName == AppRoutes.chats || previousRoute == null) {
      _shell?.showNavBarAgain();
    }
  }
}