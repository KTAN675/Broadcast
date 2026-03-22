  import 'package:flutter/material.dart';

  class AppColors {

    /// Main App Background
    static const Color background = Color(0xFF121212);

    /// Chat Sent Bubble
    static const Color chatPrimary = Color(0xFFD3AF37);

    /// Primary Gradient Colors
    static const Color primaryLight = Color(0xFFFFFF83);
    static const Color primaryDark = Color(0xFFC3AD00);

    /// Gradient Start / End
    static const List<Color> primaryGradient = [
      primaryLight,
      primaryDark,
    ];

    /// Common Colors
    static const Color white = Color(0xFFFFFFFF);
    static const Color grey = Color(0xFF9E9E9E);
    static const Color lightGrey = Color(0xFF2A2A2A);

    /// Onboarding Gradient Colors
    static const Color onboardingBlack = Color(0xFF121212);
    static const Color onboardingOrange = Color(0xFFFFAE00);
    static const Color onboardingPurple = Color(0xFF983DFF);
  }