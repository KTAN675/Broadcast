import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../../../constant/app_textstyle.dart';
import '../../../widgets/background/auth_background.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../../../widgets/responsive/responsive.dart';
import '../../../widgets/auth/auth_input_field.dart';
import '../../../widgets/auth/auth_dropdown_field.dart';
import 'signup_student_controller.dart';

class SignupStudentView extends GetView<SignupStudentController> {
  const SignupStudentView({super.key});

  @override
  Widget build(BuildContext context) {

    final r = Responsive(context);

    return AuthBackground(
      child: GetBuilder<SignupStudentController>(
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
                          "Create Your Student Account",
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
                          hint: "9696969696",
                        ),

                        SizedBox(height: r.hp(2)),

                        /// LOCATION
                        _label("Location"),
                        AuthInputField(
                          controller: controller.locationController,
                          hint: "Enter location",
                        ),

                        SizedBox(height: r.hp(2)),

                        /// DOB
                        _label("Date Of Birth"),
                        AuthInputField(
                          controller: controller.dobController,
                          hint: "YYYY/MM/DD",
                          isDatePicker: true,
                          onDateSelected: controller.onDateSelected,
                        ),

                        SizedBox(height: r.hp(2)),

                        /// AGE
                        _label("Age"),
                        AuthInputField(
                          controller: controller.ageController,
                          hint: "Age",
                          keyboardType: TextInputType.number,
                          readOnly: true,
                        ),

                        SizedBox(height: r.hp(2)),

                        /// STANDARD
                        _label("Standard"),
                        AuthDropdownField(
                          hint: "Select Standard",
                          value: controller.standard,
                          items: const [
                            "8th",
                            "9th",
                            "10th",
                            "11th",
                            "12th"
                          ],
                          onChanged: controller.selectStandard,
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
                            Get.back();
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

  Widget _label(String text) {
    return Text(text, style: AppTextStyles.body);
  }
}