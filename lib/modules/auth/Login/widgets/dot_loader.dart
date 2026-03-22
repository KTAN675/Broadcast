import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

/// Three animated dots — replaces CircularProgressIndicator everywhere in login.
/// Use [dark: true] when placing on the gold/yellow button background.
class DotLoader extends StatefulWidget {
  final bool dark;

  const DotLoader({super.key, this.dark = false});

  @override
  State<DotLoader> createState() => _DotLoaderState();
}

class _DotLoaderState extends State<DotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.dark ? Colors.black : AppColors.chatPrimary;

    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final phase = ((_anim.value * 3) - i).clamp(0.0, 1.0);
          final scale =
              0.6 + (0.4 * (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0));
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.4 + 0.6 * scale),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}