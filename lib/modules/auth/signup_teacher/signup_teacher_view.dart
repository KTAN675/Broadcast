import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_textstyle.dart';
import '../../../constant/app_colors.dart';
import '../../../widgets/background/auth_background.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../../../widgets/responsive/responsive.dart';
import '../../../widgets/auth/auth_input_field.dart';
import '../../../widgets/auth/auth_dropdown_field.dart';
import 'signup_teacher_controller.dart';

class SignupTeacherView extends GetView<SignupTeacherController> {
  const SignupTeacherView({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);

    return AuthBackground(
      child: GetBuilder<SignupTeacherController>(
        builder: (controller) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: r.wp(6)),
            child: Column(
              children: [

                /// FORM
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        SizedBox(height: r.hp(10)),

                        /// TITLE
                        Text(
                          "Sign Up",
                          style: AppTextStyles.headingLarge
                              .copyWith(fontSize: r.sp(40)),
                        ),

                        SizedBox(height: r.hp(1)),

                        Text(
                          "Create Your Teacher Account",
                          style: AppTextStyles.body,
                        ),

                        SizedBox(height: r.hp(4)),

                        /// FULL NAME
                        _label("Full Name"),
                        AuthInputField(
                          controller: controller.nameController,
                          hint: "Enter full name",
                        ),

                        SizedBox(height: r.hp(2)),

                        /// PHONE
                        _label("Phone Number"),
                        AuthInputField(
                          controller: controller.phoneController,
                          hint: "9696969696",
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                        ),

                        SizedBox(height: r.hp(2)),

                        /// ERP
                        _label("ERP ID"),
                        AuthInputField(
                          controller: controller.erpController,
                          hint: "Enter ERP ID",
                        ),

                        SizedBox(height: r.hp(2)),

                        /// EDUCATION
                        _label("Education"),
                        AuthDropdownField(
                          hint: "Select education",
                          value: controller.education,
                          items: const ["B.Ed", "M.Ed", "PhD"],
                          onChanged: controller.selectEducation,
                        ),

                        SizedBox(height: r.hp(2)),

                        /// DEGREE
                        _label("Degree"),
                        AuthInputField(
                          controller: controller.degreeController,
                          hint: "Enter Degree",
                        ),

                        SizedBox(height: r.hp(2)),

                        /// SUBJECT
                        _label("Subject Taught"),
                        AuthDropdownField(
                          hint: "Select subject",
                          value: controller.subject,
                          items: const ["Math", "Science", "English"],
                          onChanged: controller.selectSubject,
                        ),

                        SizedBox(height: r.hp(3)),

                        /// DIVIDER
                        const Divider(color: AppColors.grey),

                        SizedBox(height: r.hp(2)),

                        /// ID PROOF
                        Text(
                          "ID Proof (Optional)",
                          style: AppTextStyles.body,
                        ),

                        SizedBox(height: r.hp(1)),

                        Container(
                          height: r.hp(6),
                          decoration: BoxDecoration(
                            color: AppColors.lightGrey,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [

                              Text(
                                "Upload ID Proof",
                                style: AppTextStyles.caption,
                              ),

                              const Icon(
                                Icons.cloud_upload_rounded,
                                color: AppColors.primaryDark,
                              )
                            ],
                          ),
                        ),

                        SizedBox(height: r.hp(4)),

                        /// LOGIN TEXT
                        GestureDetector(
                          onTap: () {
                            Get.offAllNamed('/login', arguments: "student");
                          },
                          child: Text.rich(
                            TextSpan(
                              text: "Already have an account? ",
                              style: AppTextStyles.caption,
                              children: [
                                TextSpan(
                                  text: "Log in",
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: r.hp(3)),
                      ],
                    ),
                  ),
                ),

                /// CONTINUE BUTTON
                AppPrimaryButton(
                  height: r.hp(6),
                  title: "Continue",
                  onTap: controller.signup,
                ),

                SizedBox(height: r.hp(3)),
              ],
            ),
          );
        },
      ),
    );
  }

  /// LABEL
  Widget _label(String text) {
    return Text(text, style: AppTextStyles.body);
  }
}