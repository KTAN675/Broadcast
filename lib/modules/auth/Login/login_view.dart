import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../widgets/background/auth_background.dart';
import '../../../widgets/responsive/responsive.dart';
import 'login_controller.dart';
import 'widgets/dot_loader.dart';
import 'widgets/login_button.dart';
import 'widgets/otp_field.dart';
import 'widgets/phone_field.dart';
import 'widgets/send_otp_row.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return AuthBackground(
      child: GetBuilder<LoginController>(
        builder: (ctrl) => Padding(
          padding: EdgeInsets.symmetric(horizontal: r.wp(6)),
          child: Column(
            children: [

              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      SizedBox(height: r.hp(12)),

                      Text(
                        "Login as\n${ctrl.role.capitalizeFirst}",
                        style: AppTextStyles.headingLarge
                            .copyWith(fontSize: r.sp(40)),
                      ),

                      SizedBox(height: r.hp(4)),

                      Text("Phone number", style: AppTextStyles.body),
                      SizedBox(height: r.hp(1)),
                      PhoneField(controller: ctrl.phoneController),

                      SizedBox(height: r.hp(2)),

                      SendOtpRow(controller: ctrl),

                      if (ctrl.otpSent) ...[
                        SizedBox(height: r.hp(2.5)),
                        Text("OTP", style: AppTextStyles.body),
                        SizedBox(height: r.hp(1)),
                        OtpField(controller: ctrl.otpController),
                      ],

                      SizedBox(height: r.hp(5)),

                      LoginButton(
                        controller: ctrl,
                        height: r.hp(6.5),
                      ),

                      SizedBox(height: r.hp(4)),
                    ],
                  ),
                ),
              ),

              /// Sign up link
              Padding(
                padding: EdgeInsets.only(bottom: r.hp(3)),
                child: Center(
                  child: Text.rich(
                    TextSpan(
                      text: "Don't have an account? ",
                      style: AppTextStyles.caption,
                      children: [
                        TextSpan(
                          text: "Sign up",
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.chatPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = ctrl.goToSignup,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}