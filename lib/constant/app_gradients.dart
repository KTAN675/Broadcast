import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {

  static const LinearGradient primaryGradient = LinearGradient(
    colors: AppColors.primaryGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient loginBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.onboardingOrange,
      AppColors.onboardingBlack,
    ],
  );
}