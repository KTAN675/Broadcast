import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/app_colors.dart';
import '../../constant/app_textstyle.dart';
import 'settings_controller.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_tile.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      builder: (ctrl) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 20),

                  Text('Settings', style: AppTextStyles.headingLarge),

                  const SizedBox(height: 32),

                  // ── Centered profile ───────────────────────────────────────
                  Center(
                    child: Column(
                      children: [

                        // Avatar with edit badge
                        GestureDetector(
                          onTap: () => ctrl.showPhotoOptions(context),
                          child: Stack(
                            children: [
                              // Avatar circle
                              Container(
                                width: 92,
                                height: 92,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.lightGrey,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ctrl.isUploadingPhoto
                                    ? const Center(
                                  child: SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: AppColors.chatPrimary,
                                    ),
                                  ),
                                )
                                    : ctrl.profileImageUrl != null
                                    ? Image.network(
                                  ctrl.profileImageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _initials(ctrl),
                                )
                                    : _initials(ctrl),
                              ),

                              // Edit badge
                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: AppColors.chatPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.black,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          ctrl.userName,
                          style: AppTextStyles.title.copyWith(fontSize: 20),
                        ),

                        const SizedBox(height: 6),

                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.chatPrimary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ctrl.userSubtitle,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.chatPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  // ── Section 1: Messaging ───────────────────────────────────
                  SettingsSection(
                    children: [
                      SettingsTile(
                        icon:  Icons.campaign_outlined,
                        title: 'Broadcast Messages',
                        onTap: ctrl.openBroadcastMessages,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Section 2: Preferences ─────────────────────────────────
                  SettingsSection(
                    children: [
                      SettingsTile(
                        icon:  Icons.lock_outline_rounded,
                        title: 'Privacy',
                        onTap: ctrl.openPrivacy,
                      ),
                      SettingsTile(
                        icon:  Icons.notifications_outlined,
                        title: 'Notifications',
                        trailing: _NotifBadge(on: ctrl.notificationsEnabled),
                        onTap: ctrl.openNotifications,
                      ),
                      SettingsTile(
                        icon:  Icons.help_outline_rounded,
                        title: 'Help',
                        onTap: ctrl.openHelp,
                      ),
                      SettingsTile(
                        icon:        Icons.logout_rounded,
                        title:       'Logout',
                        titleColor:  Colors.redAccent,
                        iconColor:   Colors.redAccent,
                        showChevron: false,
                        onTap:       ctrl.logout,
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  Center(
                    child: Text(
                      'Broadcast v1.0.0',
                      style: AppTextStyles.caption.copyWith(fontSize: 11),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _initials(SettingsController ctrl) {
    return Center(
      child: Text(
        ctrl.userName.isNotEmpty ? ctrl.userName[0].toUpperCase() : '?',
        style: AppTextStyles.headingLarge.copyWith(
          color: AppColors.chatPrimary,
          fontSize: 36,
        ),
      ),
    );
  }
}

// ─── NOTIFICATION BADGE ───────────────────────────────────────────────────────

class _NotifBadge extends StatelessWidget {
  final bool on;
  const _NotifBadge({required this.on});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: on
            ? AppColors.chatPrimary.withValues(alpha: 0.15)
            : Colors.white10,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        on ? 'On' : 'Off',
        style: TextStyle(
          color:      on ? AppColors.chatPrimary : AppColors.grey,
          fontSize:   12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}