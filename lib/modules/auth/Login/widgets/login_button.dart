import 'package:flutter/material.dart';
import '../login_controller.dart';
import 'dot_loader.dart';

class LoginButton extends StatelessWidget {
  final LoginController controller;
  final double height;

  const LoginButton({
    super.key,
    required this.controller,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = controller.canLogin && !controller.isLoading;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: enabled
            ? const LinearGradient(
          colors: [Color(0xFFFFFF83), Color(0xFFC3AD00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : const LinearGradient(
          colors: [Color(0xFF2A2A2A), Color(0xFF222222)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? controller.login : null,
          child: Center(
            child: controller.isLoading
                ? const DotLoader(dark: true)
                : Text(
              controller.otpSent ? "Log in" : "Enter OTP to continue",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',
                color: enabled ? Colors.black : const Color(0xFF555555),
              ),
            ),
          ),
        ),
      ),
    );
  }
}