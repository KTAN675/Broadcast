import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constant/app_colors.dart';
import '../../constant/app_textstyle.dart';
import '../../routes/app_routes.dart';
import 'chats_controller.dart';
import 'navigation/chats_navigator.dart';
import 'widgets/chat_tile.dart';

class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChatsController>(

      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: controller.isSelecting
                      ? _SelectionBar(controller: controller)
                      : _NormalBar(controller: controller),
                ),

                Divider(
                  color: AppColors.lightGrey,
                  height: 1,
                  thickness: 1,
                ),

                Expanded(
                  child: controller.isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.chatPrimary,
                    ),
                  )
                      : controller.filtered.isEmpty
                      ? Center(
                    child: Text(
                      "No chats found",
                      style: AppTextStyles.caption,
                    ),
                  )
                      : RefreshIndicator(
                    color: AppColors.chatPrimary,
                    backgroundColor: AppColors.lightGrey,
                    onRefresh: () => controller.fetchChats(),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      itemCount: controller.filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        color: AppColors.lightGrey.withValues(alpha: 0.5),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final chat = controller.filtered[index];
                        return ChatTile(
                          chat: chat,
                          isSelected: controller.selectedIds.contains(chat.id),
                          isSelecting: controller.isSelecting,
                          onTap: () {
                            if (controller.isSelecting) {
                              controller.toggleSelection(chat.id);
                            } else {
                              ChatsNavigator.navigatorKey.currentState?.pushNamed(
                                AppRoutes.chatDetail,
                                arguments: chat,
                              );
                            }
                          },
                          onLongPress: () {
                            if (!controller.isSelecting) {
                              controller.enterSelectionMode(chat.id);
                            }
                          },
                          onSwipeMore: () =>
                              controller.showMoreOptions(context, chat),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NormalBar extends StatelessWidget {
  final ChatsController controller;
  const _NormalBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Chats", style: AppTextStyles.headingLarge),
          const SizedBox(height: 16),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.grey, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onChanged: controller.search,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14,
                      color: AppColors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: "Search",
                      hintStyle: AppTextStyles.caption,
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(
                controller.tabs.length,
                    (index) => GestureDetector(
                  onTap: () => controller.selectTab(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: controller.selectedTab == index
                          ? AppColors.chatPrimary
                          : AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      controller.tabs[index],
                      style: AppTextStyles.caption.copyWith(
                        color: controller.selectedTab == index
                            ? Colors.black
                            : AppColors.grey,
                        fontWeight: controller.selectedTab == index
                            ? FontWeight.w600
                            : FontWeight.w400,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionBar extends StatelessWidget {
  final ChatsController controller;
  const _SelectionBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.white),
            onPressed: controller.exitSelectionMode,
          ),
          Expanded(
            child: Text(
              "${controller.selectedIds.length} Selected",
              style: AppTextStyles.headingMedium.copyWith(fontSize: 18),
            ),
          ),
          GestureDetector(
            onTap: controller.markSelectedAsRead,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.chatPrimary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Mark as read",
                style: AppTextStyles.caption.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}