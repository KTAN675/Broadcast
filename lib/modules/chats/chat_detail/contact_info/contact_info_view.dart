import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';
import '../../../../data/models/chat_model.dart';
import '../../../../routes/app_routes.dart';
import '../../../../utils/app_toast.dart';
import '../../navigation/chats_navigator.dart';
import 'contact_info_controller.dart';

class ContactInfoView extends GetView<ContactInfoController> {
  const ContactInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leadingWidth: 40,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Padding(
            padding: EdgeInsets.only(left: 12),
            child: Icon(Icons.arrow_back_ios,
                color: AppColors.white, size: 20),
          ),
        ),
        title: Text(
          controller.isGroup ? 'Group Info' : 'Contact Info',
          style: AppTextStyles.title,
        ),
        centerTitle: true,
        // Three-dot menu only for teachers viewing a student
        actions: [
          if (!controller.isGroup && controller.currentRole == 'teacher')
            IconButton(
              icon: const Icon(Icons.more_vert, color: AppColors.white),
              onPressed: controller.isLoading
                  ? null
                  : () => _showCardSheet(context, controller),
            ),
        ],
      ),
      body: GetBuilder<ContactInfoController>(
        init: controller,
        builder: (c) {
          if (c.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.chatPrimary),
            );
          }
          return _buildBody(context, c);
        },
      ),
    );
  }

  // ─── MAIN BODY ─────────────────────────────────────────────────────────────

  Widget _buildBody(BuildContext context, ContactInfoController c) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [

        // ── Avatar + name + subtitle ──────────────────────────────────────
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightGrey,
            ),
            child: c.chat.avatarUrl != null
                ? ClipOval(
              child: Image.network(
                c.chat.avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _avatarFallback(c),
              ),
            )
                : _avatarFallback(c),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(c.chat.name, style: AppTextStyles.headingMedium),
        ),
        if (c.memberSubtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Center(
            child: Text(c.memberSubtitle, style: AppTextStyles.caption),
          ),
        ],
        const SizedBox(height: 24),

        // ── About / status (only if there's content) ─────────────────────
        if (c.displayAbout.isNotEmpty) ...[
          _buildSection([
            _buildInfoTile(
              title: c.displayAbout,
              subtitle: c.isGroup ? 'Group description' : 'About',
            ),
          ]),
          const SizedBox(height: 12),
        ],

        // ── Media, links and docs ─────────────────────────────────────────
        _buildSection([
          _buildNavTile(
            icon: Icons.photo_outlined,
            title: 'Media, link and docs',
            onTap: () => ChatsNavigator.navigatorKey.currentState?.pushNamed(
              AppRoutes.chatMediaGallery,
              arguments: c.chat,
            ),
          ),
        ]),
        const SizedBox(height: 12),

        // ── Save to Photos (user can change path) ─────────────────────────
        _buildSection([
          _buildNavTile(
            icon: Icons.download_outlined,
            title: 'Save to Photos',
            trailing: c.saveToPhotosLabel,
            onTap: () => _showSavePathSheet(context, c),
          ),
        ]),
        const SizedBox(height: 12),

        // ── Contact details — taps opens student card dialog ─────────────
        if (!c.isGroup && c.currentRole == 'teacher' && c.profile != null)
          _buildSection([
            _buildNavTile(
              icon: Icons.person_outline_rounded,
              title: 'Contact Details',
              onTap: () => _showCardDialog(context, c),
            ),
          ])
        else if (c.isGroup)
          _buildSection([
            _buildNavTile(
              icon: Icons.group_outlined,
              title: 'Group Members',
              onTap: () {},
            ),
          ]),
        const SizedBox(height: 12),

        // ── Batches in common (private chats, both roles) ─────────────────
        if (!c.isGroup) ...[
          // Determine which batch list to show based on role
          Builder(builder: (context) {
            final batches = c.currentRole == 'teacher'
                ? (c.profile?.sharedBatches ?? [])
                : c.studentSharedBatches;

            if (batches.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    '${batches.length} '
                        '${batches.length == 1 ? 'Batch' : 'Batches'} in Common',
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
                _buildSection(
                  batches
                      .asMap()
                      .entries
                      .map((e) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (e.key > 0) _buildDivider(),
                      _buildBatchTile(e.value),
                    ],
                  ))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
        ],

        // ── Report ────────────────────────────────────────────────────────
        _buildSection([
          _buildDangerTile(
            title: 'Report ${c.chat.name}',
            onTap: () => _confirmReport(context),
          ),
        ]),

        const SizedBox(height: 40),
      ],
    );
  }

  // ─── AVATAR FALLBACK ───────────────────────────────────────────────────────

  Widget _avatarFallback(ContactInfoController c) {
    final name = c.chat.name;
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppTextStyles.headingMedium.copyWith(
          color: AppColors.chatPrimary,
          fontSize: 36,
        ),
      ),
    );
  }

  // ─── SECTION WRAPPER ───────────────────────────────────────────────────────

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildDivider() => const Divider(
    color: AppColors.background,
    height: 1,
    thickness: 1,
    indent: 16,
  );

  // ─── INFO TILE ─────────────────────────────────────────────────────────────

  Widget _buildInfoTile({
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.body),
          const SizedBox(height: 4),
          Text(subtitle,
              style: AppTextStyles.caption.copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  // ─── NAV TILE ──────────────────────────────────────────────────────────────

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.grey, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: AppTextStyles.body.copyWith(fontSize: 15)),
            ),
            if (trailing != null) ...[
              Text(trailing, style: AppTextStyles.caption),
              const SizedBox(width: 4),
            ],
            const Icon(Icons.chevron_right, color: AppColors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  // ─── BATCH TILE ────────────────────────────────────────────────────────────

  Widget _buildBatchTile(SharedBatch batch) {
    return InkWell(
      onTap: () {
        // Navigate to this batch's group chat
        final batchChat = ChatModel(
          id:          batch.id.toString(),
          name:        batch.name,
          lastMessage: '',
          time:        '',
          unreadCount: 0,
          isGroup:     true,
        );
        ChatsNavigator.navigatorKey.currentState?.pushNamed(
          AppRoutes.chatDetail,
          arguments: batchChat,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.group,
                  color: AppColors.chatPrimary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                batch.name,
                style: AppTextStyles.body.copyWith(fontSize: 15),
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  // ─── DANGER TILE ───────────────────────────────────────────────────────────

  Widget _buildDangerTile({
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: SizedBox(
          width: double.infinity,
          child: Text(
            title,
            style: AppTextStyles.body.copyWith(
              color: Colors.red,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  // ─── CONTACT DETAILS DIALOG: card only, no download ──────────────────────

  void _showCardDialog(BuildContext context, ContactInfoController c) {
    final p = c.profile;
    if (p == null) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _StudentCard(profile: p),
            Positioned(
              top: -14,
              right: -14,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.lightGrey,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close,
                      color: AppColors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── THREE-DOT SHEET: card + download button ───────────────────────────────

  void _showCardSheet(BuildContext context, ContactInfoController c) {
    final p = c.profile;
    if (p == null) {
      AppToast.show('Profile not loaded yet');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // drag handle
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // ── Student card (capturable) ──
            RepaintBoundary(
              key: c.cardKey,
              child: _StudentCard(profile: p),
            ),

            const SizedBox(height: 16),

            // ── Download button ──
            SizedBox(
              width: double.infinity,
              height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: AppColors.primaryGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: c.isDownloading ? null : c.downloadCard,
                  child: c.isDownloading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.background),
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.download_outlined,
                          color: AppColors.background, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Download Card',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.background,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SAVE PATH SHEET ───────────────────────────────────────────────────────

  void _showSavePathSheet(BuildContext context, ContactInfoController c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.lightGrey,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.grey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Save to Photos',
                style: AppTextStyles.title),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              c.saveToPhotosPath ?? 'Default gallery',
              style: AppTextStyles.caption,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.folder_outlined,
                color: AppColors.white),
            title: Text('Choose folder', style: AppTextStyles.body),
            onTap: () {
              Get.back();
              c.pickSavePath();
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined,
                color: AppColors.white),
            title: Text('Use default gallery', style: AppTextStyles.body),
            onTap: () {
              Get.back();
              c.resetSavePath();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─── DIALOGS ───────────────────────────────────────────────────────────────

  void _confirmReport(BuildContext context) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.lightGrey,
        title: Text('Report ${controller.chat.name}',
            style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will send a report to the admin.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: AppTextStyles.body.copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Reason (optional)',
                hintStyle: AppTextStyles.caption,
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: AppTextStyles.caption),
          ),
          TextButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              Get.back();
              controller.reportContact(reason: reason.isEmpty ? null : reason);
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ─── STUDENT CARD WIDGET ────────────────────────────────────────────────────
// Matches the card design from the screenshot (shown in the three-dot sheet)

class _StudentCard extends StatelessWidget {
  final StudentProfile profile;
  const _StudentCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Top row: avatar + name + standard ──
            Row(
              children: [
                _avatar(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.standard,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Info grid ──
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _infoCell(
                        icon: Icons.phone_outlined,
                        value: profile.phone,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _infoCell(
                        icon: Icons.badge_outlined,
                        value: 'ERP ID : ${profile.erpId}',
                      )),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _infoCell(
                        icon: Icons.calendar_today_outlined,
                        value: profile.dateOfBirth,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _infoCell(
                        icon: Icons.location_on_outlined,
                        value: profile.location,
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),  // Container
    ); // ConstrainedBox
  }

  Widget _avatar() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade300,
      ),
      clipBehavior: Clip.antiAlias,
      child: profile.profileImageUrl != null
          ? Image.network(
        profile.profileImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _initials(),
      )
          : _initials(),
    );
  }

  Widget _initials() {
    return Center(
      child: Text(
        profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _infoCell({required IconData icon, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.chatPrimary, size: 17),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}