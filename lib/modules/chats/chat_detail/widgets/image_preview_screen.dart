import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../constant/app_colors.dart';

class ImagePreviewScreen extends StatefulWidget {
  final List<String> imagePaths;
  final int initialIndex;
  final String senderName;
  final String time;

  const ImagePreviewScreen({
    super.key,
    required this.imagePaths,
    required this.initialIndex,
    required this.senderName,
    required this.time,
  });

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {

  late PageController _pageController;
  late int _currentIndex;
  bool _showControls = true;
  bool _isSaving = false;

  double _dragY = 0;
  double _dragScale = 1.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _pageController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleControls() =>
      setState(() => _showControls = !_showControls);

  String get _currentPath => widget.imagePaths[_currentIndex];

  bool _isUrl(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  // ─── DOWNLOAD TO TEMP ───────────────────────────────

  Future<String> _downloadToTemp(String url) async {
    final fileName = url.split('/').last.split('?').first;
    final dir = await getTemporaryDirectory();
    final savePath = '${dir.path}/$fileName';
    final file = File(savePath);

    if (await file.exists()) return savePath; // already cached

    final response = await http.get(Uri.parse(url));
    await file.writeAsBytes(response.bodyBytes);
    return savePath;
  }

  // ─── SAVE TO GALLERY ────────────────────────────────

  Future<void> _download() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      String localPath = _currentPath;

      // If remote URL — download first
      if (_isUrl(_currentPath)) {
        localPath = await _downloadToTemp(_currentPath);
      }

      await Gal.putImage(localPath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Saved to gallery",
                style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Failed to save",
                style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ─── SHARE ──────────────────────────────────────────

  Future<void> _share() async {
    try {
      String localPath = _currentPath;

      if (_isUrl(_currentPath)) {
        localPath = await _downloadToTemp(_currentPath);
      }

      await Share.shareXFiles(
        [XFile(localPath)],
        text: "Shared from chat",
      );
    } catch (e) {
      debugPrint("Share error: $e");
    }
  }

  // ─── SWIPE DOWN TO CLOSE ────────────────────────────

  void _onVerticalDragUpdate(DragUpdateDetails d) {
    if (d.delta.dy > 0) {
      setState(() {
        _dragY += d.delta.dy;
        _dragScale = (1.0 - (_dragY / 400)).clamp(0.7, 1.0);
      });
    }
  }

  void _onVerticalDragEnd(DragEndDetails d) {
    if (_dragY > 120 || d.primaryVelocity! > 600) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragY = 0;
        _dragScale = 1.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragUpdate: _onVerticalDragUpdate,
        onVerticalDragEnd: _onVerticalDragEnd,
        onTap: _toggleControls,
        child: Stack(
          children: [

            // ── PAGE VIEW ──
            AnimatedContainer(
              duration: const Duration(milliseconds: 50),
              transform: Matrix4.translationValues(0, _dragY, 0)
                ..scale(_dragScale),
              transformAlignment: Alignment.center,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.imagePaths.length,
                onPageChanged: (i) =>
                    setState(() => _currentIndex = i),
                itemBuilder: (_, i) => _ZoomablePage(
                  imagePath: widget.imagePaths[i],
                ),
              ),
            ),

            // ── TOP BAR ──
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 4),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios,
                              color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.senderName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                widget.time,
                                style: TextStyle(
                                  color: Colors.white
                                      .withValues(alpha: 0.7),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (widget.imagePaths.length > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color:
                              Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${_currentIndex + 1} / ${widget.imagePaths.length}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),

                        IconButton(
                          icon: _isSaving
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Icon(Icons.download_outlined,
                              color: Colors.white, size: 24),
                          onPressed: _download,
                        ),
                        IconButton(
                          icon: const Icon(Icons.share_outlined,
                              color: Colors.white, size: 24),
                          onPressed: _share,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── BOTTOM DOTS ──
            if (widget.imagePaths.length > 1)
              Positioned(
                bottom: 32,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      widget.imagePaths.length,
                          (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin:
                        const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _currentIndex ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _currentIndex
                              ? AppColors.chatPrimary
                              : Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            if (_dragY > 20)
              const Positioned(
                bottom: 80,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    "Release to close",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── ZOOMABLE PAGE ──────────────────────────────────────────────────────────

class _ZoomablePage extends StatefulWidget {
  final String imagePath;
  const _ZoomablePage({required this.imagePath});

  @override
  State<_ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<_ZoomablePage> {
  final TransformationController _ctrl = TransformationController();

  bool _isUrl(String path) =>
      path.startsWith('http://') || path.startsWith('https://');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _ctrl,
      minScale: 0.5,
      maxScale: 5.0,
      child: Center(
        child: _isUrl(widget.imagePath)
            ? Image.network(
          widget.imagePath,
          fit: BoxFit.contain,
          loadingBuilder: (_, child, progress) =>
          progress == null
              ? child
              : const Center(
            child: CircularProgressIndicator(
              color: AppColors.chatPrimary,
              strokeWidth: 2,
            ),
          ),
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image_outlined,
            color: Colors.white54,
            size: 60,
          ),
        )
            : Image.file(
          File(widget.imagePath),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image_outlined,
            color: Colors.white54,
            size: 60,
          ),
        ),
      ),
    );
  }
}