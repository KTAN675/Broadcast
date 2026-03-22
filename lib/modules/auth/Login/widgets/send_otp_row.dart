import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';
import '../login_controller.dart';
import 'dot_loader.dart';

class SendOtpRow extends StatelessWidget {
  final LoginController controller;

  const SendOtpRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    if (!controller.otpSent) {
      return Center(
        child: controller.isSendingOtp
            ? const DotLoader()
            : GestureDetector(
          onTap: controller.sendOtp,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.chatPrimary, width: 1.5),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              "Send OTP",
              style: AppTextStyles.body.copyWith(
                color: AppColors.chatPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: controller.canResend
          ? GestureDetector(
        onTap: controller.resendOtp,
        child: Text(
          "Resend OTP",
          style: AppTextStyles.body.copyWith(
            color: AppColors.chatPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      )
          : Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.grey, size: 16),
          const SizedBox(width: 6),
          Text(
            "Resend in ${controller.secondsRemaining.toString().padLeft(2, '0')}s",
            style: AppTextStyles.caption.copyWith(color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}