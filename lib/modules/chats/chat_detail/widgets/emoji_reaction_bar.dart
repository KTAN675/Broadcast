import 'package:flutter/material.dart';

/// Emoji reaction picker that appears above the tapped bubble.
///
/// Positioning is clamped to screen bounds so it never gets
/// clipped on small screens or when the keyboard is open.
class EmojiReactionBar extends StatefulWidget {
  final Offset position;   // Global top-left of the bubble
  final bool isMine;
  final Function(String) onSelect;
  final VoidCallback onDismiss;

  const EmojiReactionBar({
    super.key,
    required this.position,
    required this.isMine,
    required this.onSelect,
    required this.onDismiss,
  });

  @override
  State<EmojiReactionBar> createState() => _EmojiReactionBarState();
}

class _EmojiReactionBarState extends State<EmojiReactionBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  static const List<String> _emojis = ["❤️", "👍", "😂", "😮", "😢", "🙏"];
  static const double _barWidth = 280.0;
  static const double _barHeight = 56.0;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);
    _opacity = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final safeTop = MediaQuery.of(context).padding.top;

    // Horizontal: anchor to right edge of sent, left edge of received
    double left = widget.isMine
        ? widget.position.dx - _barWidth + 60
        : widget.position.dx;

    left = left.clamp(8.0, screenSize.width - _barWidth - 8);

    // Vertical: appear above the bubble with a small gap
    double top = widget.position.dy - _barHeight - 8;
    top = top.clamp(safeTop + 8, screenSize.height - _barHeight - 8);

    return GestureDetector(
      onTap: widget.onDismiss,
      behavior: HitTestBehavior.opaque,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: _barWidth,
              height: _barHeight,
              child: FadeTransition(
                opacity: _opacity,
                child: ScaleTransition(
                  scale: _scale,
                  alignment: widget.isMine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _emojis.map((emoji) {
                        return GestureDetector(
                          onTap: () => widget.onSelect(emoji),
                          child: Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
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