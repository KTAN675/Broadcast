import 'dart:io';
import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';
import '../../../../data/models/message_model.dart';

class ChatInputBar extends StatefulWidget {
  final TextEditingController controller;
  final MessageModel? replyingTo;
  final VoidCallback onSend;
  final VoidCallback onClearReply;
  final VoidCallback? onTyping;           // ✅ NEW: Live typing
  final VoidCallback? onStoppedTyping;    // ✅ NEW: Live typing
  final Function(String path)? onImageSelected;
  final Function(String path, String name)? onFileSelected;
  final Function(String path, String caption)? onImageWithCaption;
  final Function(List<String> paths)? onImagesSelected;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.replyingTo,
    required this.onSend,
    required this.onClearReply,
    this.onTyping,
    this.onStoppedTyping,
    this.onImageSelected,
    this.onFileSelected,
    this.onImageWithCaption,
    this.onImagesSelected,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar>
    with SingleTickerProviderStateMixin {
  bool _hasText = false;
  bool _showAttachPanel = false;
  final ImagePicker _picker = ImagePicker();
  final FocusNode _focusNode = FocusNode();
  late final AnimationController _panelAnim;
  late final Animation<double> _panelHeight;

  // ✅ LIVE TYPING SUPPORT
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _panelAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _panelHeight = CurvedAnimation(
      parent: _panelAnim,
      curve: Curves.easeOutCubic,
    );
    _focusNode.addListener(() {
      if (_focusNode.hasFocus && _showAttachPanel) _closePanel();
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    _panelAnim.dispose();
    _typingTimer?.cancel();  // ✅ CLEANUP
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }

    // ✅ LIVE TYPING LOGIC
    _handleTyping(hasText);
  }

  // ✅ LIVE TYPING HANDLER
  void _handleTyping(bool hasText) {
    _typingTimer?.cancel();

    if (hasText) {
      // Start typing
      widget.onTyping?.call();

      // Stop typing after 1.5s of inactivity
      _typingTimer = Timer(const Duration(milliseconds: 1500), () {
        widget.onStoppedTyping?.call();
      });
    } else {
      // Immediately stop typing when text is cleared
      widget.onStoppedTyping?.call();
    }
  }

  void _closePanel() {
    if (!mounted) return;
    setState(() => _showAttachPanel = false);
    _panelAnim.reverse();
  }

  void _toggleAttachPanel() {
    if (_showAttachPanel) {
      _closePanel();
      _focusNode.requestFocus();
    } else {
      _focusNode.unfocus();
      Future.delayed(const Duration(milliseconds: 50), () {
        if (!mounted) return;
        setState(() => _showAttachPanel = true);
        _panelAnim.forward();
      });
    }
  }

  // ── CAMERA ──
  Future<void> _openCamera() async {
    _closePanel();
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) {
      _showPermissionDialog("Camera access denied. Enable it in Settings.");
      return;
    }
    if (status.isDenied) return;

    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        // Resize to max 1280px on either side — same as WhatsApp.
        // image_picker handles the resize natively before returning the path,
        // so no extra package is needed. A 12MP photo becomes ~200–400 KB.
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file != null && mounted) _showCaptionSheet(file.path);
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  // ── PHOTOS ──
  Future<void> _pickPhoto() async {
    PermissionStatus status = await Permission.photos.request();
    if (status.isDenied) status = await Permission.storage.request();
    if (status.isPermanentlyDenied) {
      _showPermissionDialog("Photo access denied. Enable it in Settings.");
      return;
    }
    if (status.isDenied) return;

    try {
      final List<XFile> files = await _picker.pickMultiImage(
        // Resize every selected image to max 1280px — applied to each file
        // independently before the path is returned. Prevents server-side
        // "file too large" rejections regardless of the original resolution.
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (!mounted || files.isEmpty) return;
      _closePanel();

      if (files.length == 1) {
        _showCaptionSheet(files.first.path);
      } else {
        widget.onImagesSelected?.call(files.map((f) => f.path).toList());
      }
    } catch (e) {
      debugPrint("Photo pick error: $e");
    }
  }

  // ── DOCUMENT ──
  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf', 'doc', 'docx', 'xls', 'xlsx',
          'ppt', 'pptx', 'txt', 'json', 'zip',
        ],
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.path != null) {
          _closePanel();
          widget.onFileSelected?.call(file.path!, file.name);
        }
      }
    } catch (e) {
      debugPrint("Doc pick error: $e");
    }
  }

  // ── CAPTION SHEET ──
  void _showCaptionSheet(String path) {
    _focusNode.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _ImageCaptionSheet(
          imagePath: path,
          onSend: (caption) {
            if (caption.trim().isNotEmpty) {
              widget.onImageWithCaption?.call(path, caption);
            } else {
              widget.onImageSelected?.call(path);
            }
          },
        ),
      ),
    );
  }

  void _showPermissionDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("Permission Required",
            style: AppTextStyles.body.copyWith(color: AppColors.white)),
        content: Text(message, style: AppTextStyles.caption),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: AppColors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text("Settings",
                style: TextStyle(color: AppColors.chatPrimary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(color: AppColors.lightGrey, height: 1, thickness: 1),
        if (widget.replyingTo != null) _buildReplyPreview(),
        _buildInputRow(),
        SizeTransition(
          sizeFactor: _panelHeight,
          axisAlignment: -1,
          child: _buildAttachPanel(),
        ),
      ],
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      color: const Color(0xFF1E1E1E),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.chatPrimary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.reply, color: AppColors.chatPrimary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.replyingTo!.isMine ? "You" : "Student",
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.chatPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.replyingTo!.text.isNotEmpty
                      ? widget.replyingTo!.text
                      : "📷 Photo",
                  style: AppTextStyles.caption.copyWith(
                      fontSize: 12,
                      color: AppColors.grey
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onClearReply,
            child: const Icon(Icons.close, color: AppColors.grey, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow() {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Attach button
          GestureDetector(
            onTap: _toggleAttachPanel,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: _showAttachPanel
                    ? AppColors.chatPrimary
                    : const Color(0xFF2A2A2A),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _showAttachPanel ? Icons.keyboard_alt_outlined : Icons.add,
                color: _showAttachPanel ? Colors.black : Colors.white,
                size: 22,
              ),
            ),
          ),

          // Text field ✅ LIVE TYPING INTEGRATED
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF3A3A3A)),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 15, color: Colors.white),
                cursorColor: AppColors.chatPrimary,
                decoration: const InputDecoration(
                  hintText: "Message",
                  hintStyle: TextStyle(fontSize: 15, color: Color(0xFF777777)),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Send/Camera button
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: _hasText
                ? GestureDetector(
              key: const ValueKey("send"),
              onTap: widget.onSend,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.chatPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                    Icons.send_rounded,
                    color: Colors.black,
                    size: 20
                ),
              ),
            )
                : GestureDetector(
              key: const ValueKey("camera"),
              onTap: _openCamera,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFF2A2A2A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachPanel() {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _AttachItem(
            icon: Icons.photo_library_outlined,
            label: "Photos",
            bg: const Color(0xFF1A3A5C),
            iconColor: const Color(0xFF5BABFF),
            onTap: _pickPhoto,
          ),
          _AttachItem(
            icon: Icons.camera_alt_outlined,
            label: "Camera",
            bg: const Color(0xFF2A2A2A),
            iconColor: Colors.white,
            onTap: _openCamera,
          ),
          _AttachItem(
            icon: Icons.insert_drive_file_outlined,
            label: "Document",
            bg: const Color(0xFF1A3A2A),
            iconColor: const Color(0xFF4AE098),
            onTap: _pickDocument,
          ),
        ],
      ),
    );
  }
}

// ─── ATTACH ITEM (UNCHANGED) ──
class _AttachItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color iconColor;
  final VoidCallback onTap;

  const _AttachItem({
    required this.icon,
    required this.label,
    required this.bg,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                color: Colors.white
            ),
          ),
        ],
      ),
    );
  }
}

// ─── IMAGE CAPTION SHEET (UNCHANGED) ──
class _ImageCaptionSheet extends StatefulWidget {
  final String imagePath;
  final Function(String caption) onSend;

  const _ImageCaptionSheet({required this.imagePath, required this.onSend});

  @override
  State<_ImageCaptionSheet> createState() => _ImageCaptionSheetState();
}

class _ImageCaptionSheetState extends State<_ImageCaptionSheet> {
  final _captionController = TextEditingController();

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.file(File(widget.imagePath), fit: BoxFit.contain),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: IconButton(
                  alignment: Alignment.centerLeft,
                  icon: const Icon(Icons.close, color: Colors.white, size: 26),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: bottomInset,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.85),
                    Colors.transparent,
                  ],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(12, 48, 12, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 120),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: TextField(
                        controller: _captionController,
                        maxLines: null,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        cursorColor: AppColors.chatPrimary,
                        decoration: const InputDecoration(
                          hintText: "Add a caption...",
                          hintStyle: TextStyle(color: Colors.white54, fontSize: 15),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      final caption = _captionController.text.trim();
                      Navigator.pop(context);
                      widget.onSend(caption);
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.chatPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.black, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}