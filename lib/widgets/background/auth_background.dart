import 'dart:ui';
import 'package:flutter/material.dart';
import '../../constant/app_colors.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF121212),
      body: Stack(
        children: [

          /// base background
          Container(color: const Color(0xFF121212)),

          /// figma ellipse gradient
          Positioned(
            top: -129,
            left: -219,
            child: Transform.rotate(
              angle: -62.81 * 3.1415926535 / 180,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 166.8,
                  sigmaY: 166.8,
                ),
                child: Container(
                  width: 567.76,
                  height: 366.82,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.0,
                      colors: [
                        Color(0xFFFFAE00), // orange
                        Color(0xFFFFFFFF), // white
                        Color(0x00983DFF), // purple 0% opacity
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SafeArea(child: child),
        ],
      ),
    );
  }
}