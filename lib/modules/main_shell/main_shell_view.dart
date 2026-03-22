import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../constant/app_colors.dart';
import '../../constant/app_icons.dart';
import '../chats/navigation/chats_navigator.dart';
import '../communities/navigation/communities_navigator.dart';
import '../settings/settings_view.dart';
import '../updates/navigation/updates_navigator.dart';
import 'main_shell_controller.dart';

class MainShellView extends StatelessWidget {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {

    return GetBuilder<MainShellController>(builder: (controller) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) => controller.handleBack(),
        child: Scaffold(
          backgroundColor: AppColors.background,

          /// ✅ ONE unified stack for both student & teacher
          body: IndexedStack(
            index: controller.currentIndex,
            children: const [
              UpdatesNavigator(),
              CommunitiesNavigator(),
              ChatsNavigator(),
              SettingsView(),
            ],
          ),

          /// Bottom Nav
          bottomNavigationBar: AnimatedSlide(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            offset: controller.showNavBar ? Offset.zero : const Offset(0, 1),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: controller.showNavBar ? 1.0 : 0.0,
              child: controller.showNavBar
                  ? _buildNavBar(controller)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      );
    });
  }

  // ── Bottom Navigation ─────────────────────────────────────────

  Widget _buildNavBar(MainShellController controller) {
    return BottomNavigationBar(
      currentIndex: controller.currentIndex,
      onTap: controller.changeTab,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.background,
      selectedItemColor: AppColors.chatPrimary,
      unselectedItemColor: AppColors.grey,
      elevation: 0,
      items: [
        BottomNavigationBarItem(
          icon: _icon(AppIcons.updates, controller.currentIndex == 0),
          label: "Updates",
        ),
        BottomNavigationBarItem(
          icon: _icon(AppIcons.communities, controller.currentIndex == 1),
          label: "Communities",
        ),
        BottomNavigationBarItem(
          icon: _icon(AppIcons.chats, controller.currentIndex == 2),
          label: "Chats",
        ),
        BottomNavigationBarItem(
          icon: _icon(AppIcons.settings, controller.currentIndex == 3),
          label: "Settings",
        ),
      ],
    );
  }

  Widget _icon(String icon, bool active) {
    return SvgPicture.asset(
      icon,
      height: 24,
      colorFilter: ColorFilter.mode(
        active ? AppColors.chatPrimary : AppColors.grey,
        BlendMode.srcIn,
      ),
    );
  }
}