import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // ADD THIS IMPORT
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constant/api_constant.dart';
import '../../constant/app_colors.dart';
import '../../constant/app_textstyle.dart';
import '../../constant/storage_constant.dart';
import '../../core/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_toast.dart';
import '../main_shell/main_shell_controller.dart';
import '../updates/navigation/updates_navigator.dart';

class SettingsController extends GetxController {

  String userName       = '';
  String userSubtitle   = '';
  String userRole       = '';
  String? profileImageUrl;
  bool isUploadingPhoto = false;

  bool notificationsEnabled = true;
  static const String _notifKey = 'push_notifications_enabled';

  final _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
    _loadPrefs();
  }

  void _loadUserInfo() {
    final prefs = Get.find<SharedPreferences>();
    userName        = prefs.getString(StorageConstants.studentName) ?? 'User';
    userRole        = prefs.getString(StorageConstants.role)        ?? '';
    profileImageUrl = prefs.getString(StorageConstants.profileImage);
    userSubtitle    = userRole.isNotEmpty
        ? userRole[0].toUpperCase() + userRole.substring(1)
        : '';
    update();
  }

  void _loadPrefs() {
    final prefs = Get.find<SharedPreferences>();
    notificationsEnabled = prefs.getBool(_notifKey) ?? true;
  }

  void toggleNotifications(bool v) {
    notificationsEnabled = v;
    Get.find<SharedPreferences>().setBool(_notifKey, v);
    update();
  }

  // ── Profile photo ──────────────────────────────────────────────────────────

  void showPhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => _PhotoOptionsSheet(
        controller: this,
        rootNavigator: Navigator.of(context),
      ),
    );
  }

  Future<void> pickFromGallery(NavigatorState rootNav) async {
    rootNav.pop();
    await Future.delayed(const Duration(milliseconds: 300));

    final file = await _picker.pickImage(
      source:       ImageSource.gallery,
      imageQuality: 90,
    );
    if (file == null) return;
    rootNav.push(MaterialPageRoute(
      builder: (_) => _CropScreen(
        imagePath: file.path,
        onCropped: _uploadPhoto,
      ),
    ));
  }

  Future<void> pickFromCamera(NavigatorState rootNav) async {
    rootNav.pop();
    await Future.delayed(const Duration(milliseconds: 300));

    final file = await _picker.pickImage(
      source:       ImageSource.camera,
      imageQuality: 90,
    );
    if (file == null) return;
    rootNav.push(MaterialPageRoute(
      builder: (_) => _CropScreen(
        imagePath: file.path,
        onCropped: _uploadPhoto,
      ),
    ));
  }

  void removePhoto(NavigatorState rootNav) {
    rootNav.pop();
    profileImageUrl = null;
    Get.find<SharedPreferences>().remove(StorageConstants.profileImage);
    update();
    AppToast.show('Profile photo removed');
  }

  Future<void> _uploadPhoto(String filePath) async {
    isUploadingPhoto = true;
    update();

    try {
      final prefs    = Get.find<SharedPreferences>();
      final token    = prefs.getString(StorageConstants.token) ?? '';
      final endpoint = userRole == 'teacher'
          ? '/teacher/upload-profile'
          : '/student/upload-profile';

      final url     = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final request = http.MultipartRequest('POST', url);
      request.headers['Authorization']              = 'Bearer $token';
      request.headers['Accept']                     = 'application/json';
      request.headers['ngrok-skip-browser-warning'] = 'true';

      // FIX: explicitly set contentType so multer receives 'image/png'
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          filePath,
          contentType: MediaType('image', 'png'),
        ),
      );

      final streamed = await request.send();
      final raw      = await http.Response.fromStream(streamed);

      log('Profile upload: ${raw.statusCode} ${raw.body}');

      if (raw.statusCode == 200) {
        final body   = jsonDecode(raw.body) as Map<String, dynamic>;
        final rawUrl = body['profile_image'] as String? ?? '';
        if (rawUrl.isNotEmpty) {
          final fullUrl = rawUrl.startsWith('http')
              ? rawUrl
              : '${ApiConstants.fileBaseUrl}$rawUrl';
          profileImageUrl = fullUrl;
          await prefs.setString(StorageConstants.profileImage, fullUrl);
          AppToast.show('Profile photo updated',
              backgroundColor: Colors.green.shade700);
        }
      } else {
        AppToast.show('Upload failed (${raw.statusCode})');
        log('Upload error body: ${raw.body}');
      }
    } catch (e) {
      log('_uploadPhoto error: $e');
      AppToast.show('Upload failed');
    } finally {
      isUploadingPhoto = false;
      update();
    }
  }

  // ── Notifications ──────────────────────────────────────────────────────────
  void openNotifications() {
    Get.bottomSheet(
      _NotificationsSheet(controller: this),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // ── Navigation ─────────────────────────────────────────────────────────────
  void openBroadcastMessages() {
    final nav = UpdatesNavigator.navigatorKey.currentState;
    if (nav == null) return;
    if (userRole == 'student') {
      nav.pushNamed(AppRoutes.studentNoticeBoard);
    } else {
      nav.pushNamed(AppRoutes.reminders);
    }
    if (Get.isRegistered<MainShellController>()) {
      Get.find<MainShellController>().changeTab(0);
    }
  }

  void openPrivacy() => _comingSoon('Privacy');

  void _comingSoon(String feature) {
    Get.snackbar(feature, 'Coming soon',
      snackPosition:   SnackPosition.BOTTOM,
      backgroundColor: AppColors.lightGrey,
      colorText:       AppColors.white,
      margin:          const EdgeInsets.all(16),
      borderRadius:    12,
      duration:        const Duration(seconds: 2),
      icon: const Icon(Icons.info_outline, color: AppColors.chatPrimary),
    );
  }

  void openHelp() {
    Get.dialog(AlertDialog(
      backgroundColor: AppColors.lightGrey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title:   Text('Help & Support', style: AppTextStyles.title),
      content: Text('For support, contact your institution administrator.',
          style: AppTextStyles.caption.copyWith(height: 1.6)),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Got it',
              style: TextStyle(color: AppColors.chatPrimary)),
        ),
      ],
    ));
  }

  void logout() {
    Get.dialog(Dialog(
      backgroundColor: AppColors.lightGrey,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded,
                  color: Colors.redAccent, size: 26),
            ),
            const SizedBox(height: 16),
            Text('Logout', style: AppTextStyles.title),
            const SizedBox(height: 8),
            Text('Are you sure you want to logout?',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Cancel',
                      style: AppTextStyles.body.copyWith(
                          fontSize: 14, color: AppColors.grey)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    Get.back();
                    try { await Get.find<AuthService>().logout(); } catch (_) {}
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryLight, AppColors.primaryDark],
                        begin: Alignment.topLeft,
                        end:   Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text('Logout',
                          style: AppTextStyles.body.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black)),
                    ),
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    ));
  }
}

// ─── PHOTO OPTIONS SHEET ─────────────────────────────────────────────────────

class _PhotoOptionsSheet extends StatelessWidget {
  final SettingsController controller;
  final NavigatorState rootNavigator;
  const _PhotoOptionsSheet({
    required this.controller,
    required this.rootNavigator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text('Profile Photo', style: AppTextStyles.title),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _optionBtn(
                icon:  Icons.photo_library_outlined,
                label: 'Gallery',
                color: AppColors.chatPrimary,
                onTap: () => controller.pickFromGallery(rootNavigator),
              ),
              _optionBtn(
                icon:  Icons.camera_alt_outlined,
                label: 'Camera',
                color: AppColors.chatPrimary,
                onTap: () => controller.pickFromCamera(rootNavigator),
              ),
              if (controller.profileImageUrl != null)
                _optionBtn(
                  icon:  Icons.delete_outline,
                  label: 'Remove',
                  color: Colors.redAccent,
                  onTap: () => controller.removePhoto(rootNavigator),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _optionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: AppTextStyles.caption.copyWith(color: AppColors.white)),
        ],
      ),
    );
  }
}

// ─── CROP SCREEN ─────────────────────────────────────────────────────────────

class _CropScreen extends StatefulWidget {
  final String imagePath;
  final void Function(String path) onCropped;
  const _CropScreen({required this.imagePath, required this.onCropped});

  @override
  State<_CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<_CropScreen> {
  final TransformationController _transform = TransformationController();
  bool _saving = false;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Future<void> _confirmCrop() async {
    setState(() => _saving = true);
    try {
      final imageBytes = await File(widget.imagePath).readAsBytes();
      final codec      = await instantiateImageCodec(imageBytes);
      final frame      = await codec.getNextFrame();
      final src        = frame.image;

      final size     = MediaQuery.of(context).size;
      final cropSize = size.width * 0.80;

      final imgW = src.width.toDouble();
      final imgH = src.height.toDouble();
      final imgAspect  = imgW / imgH;
      final dispAspect = size.width / size.height;

      double rendW, rendH, offX, offY;
      if (imgAspect > dispAspect) {
        rendW = size.width;
        rendH = size.width / imgAspect;
        offX  = 0;
        offY  = (size.height - rendH) / 2;
      } else {
        rendH = size.height;
        rendW = size.height * imgAspect;
        offX  = (size.width - rendW) / 2;
        offY  = 0;
      }

      final matrix = _transform.value;
      final scale  = matrix.getMaxScaleOnAxis();
      final tx     = matrix.getTranslation().x;
      final ty     = matrix.getTranslation().y;

      final cropX = (size.width  - cropSize) / 2;
      final cropY = (size.height - cropSize) / 2;

      final s2i    = imgW / rendW;
      final srcL   = ((cropX - offX - tx / scale) / scale) * s2i;
      final srcT   = ((cropY - offY - ty / scale) / scale) * s2i;
      final srcSz  = (cropSize / scale) * s2i;

      final srcRect = Rect.fromLTWH(
        srcL.clamp(0, imgW - 1),
        srcT.clamp(0, imgH - 1),
        srcSz.clamp(1, imgW - srcL.clamp(0, imgW - 1)),
        srcSz.clamp(1, imgH - srcT.clamp(0, imgH - 1)),
      );

      const out      = 512;
      final recorder = PictureRecorder();
      final canvas   = Canvas(recorder,
          Rect.fromLTWH(0, 0, out.toDouble(), out.toDouble()));
      canvas.drawImageRect(
        src,
        srcRect,
        Rect.fromLTWH(0, 0, out.toDouble(), out.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final pic      = recorder.endRecording();
      final cropped  = await pic.toImage(out, out);
      final byteData = await cropped.toByteData(format: ImageByteFormat.png);
      if (byteData == null) throw Exception('encode failed');

      final dir     = await getTemporaryDirectory();
      final outFile = File(
          '${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.png');
      await outFile.writeAsBytes(byteData.buffer.asUint8List());

      if (mounted) {
        Navigator.of(context).pop();
        widget.onCropped(outFile.path);
      }
    } catch (e) {
      log('crop error: $e');
      AppToast.show('Failed to process image');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size     = MediaQuery.of(context).size;
    final cropSize = size.width * 0.80;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [

          InteractiveViewer(
            transformationController: _transform,
            minScale:       0.5,
            maxScale:       6.0,
            boundaryMargin: const EdgeInsets.all(double.infinity),
            child: SizedBox(
              width:  size.width,
              height: size.height,
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),

          IgnorePointer(
            child: CustomPaint(
              painter: _CropOverlayPainter(
                cropSize: cropSize,
                center:   Offset(size.width / 2, size.height / 2),
              ),
            ),
          ),

          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 26),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text('Move and Scale',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: GestureDetector(
                  onTap: _saving ? null : _confirmCrop,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryLight, AppColors.primaryDark],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: _saving
                          ? const SizedBox(
                        width: 24, height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black),
                      )
                          : const Text('Use Photo',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                              fontSize: 16)),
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

// ─── CROP OVERLAY ─────────────────────────────────────────────────────────────

class _CropOverlayPainter extends CustomPainter {
  final double cropSize;
  final Offset center;
  const _CropOverlayPainter({required this.cropSize, required this.center});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(
        Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.black.withValues(alpha: 0.6),
    );

    canvas.drawCircle(center, cropSize / 2,
        Paint()..blendMode = BlendMode.clear);

    canvas.drawCircle(center, cropSize / 2,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── NOTIFICATIONS SHEET ─────────────────────────────────────────────────────

class _NotificationsSheet extends StatelessWidget {
  final SettingsController controller;
  const _NotificationsSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      builder: (ctrl) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Notifications', style: AppTextStyles.title),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close,
                        color: AppColors.grey, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Manage how you receive alerts',
                style: AppTextStyles.caption),
            const SizedBox(height: 24),
            const Divider(color: Colors.white10, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.chatPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.notifications_outlined,
                        color: AppColors.chatPrimary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Push Notifications',
                            style: AppTextStyles.body.copyWith(fontSize: 15)),
                        const SizedBox(height: 2),
                        Text('Receive alerts for new messages and notices',
                            style: AppTextStyles.caption.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  Switch(
                    value:              ctrl.notificationsEnabled,
                    onChanged:          ctrl.toggleNotifications,
                    activeColor:        AppColors.chatPrimary,
                    activeTrackColor:   AppColors.chatPrimary.withValues(alpha: 0.3),
                    inactiveTrackColor: Colors.white12,
                    inactiveThumbColor: AppColors.grey,
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}