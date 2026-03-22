import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/background/auth_background.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../../../widgets/responsive/responsive.dart';
import '../../../constant/app_textstyle.dart';
import 'walk_in_controller.dart';

class WalkInView extends GetView<WalkInController> {
  const WalkInView({super.key});

  @override
  Widget build(BuildContext context) {

    final r = Responsive(context);

    return AuthBackground(
      child: GetBuilder<WalkInController>(
        builder: (controller) {

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: r.wp(6)),
            child: Column(
              children: [

                const Spacer(),

                Text(
                  "Walk In As",
                  style: AppTextStyles.headingLarge
                      .copyWith(fontSize: r.sp(40)),
                ),

                SizedBox(height: r.hp(3)),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    _roleCard(
                      r: r,
                      image: "assets/images/teacher.png",
                      label: "Teacher",
                      selected: controller.selectedRole == "teacher",
                      onTap: () => controller.selectRole("teacher"),
                    ),

                    _roleCard(
                      r: r,
                      image: "assets/images/student.png",
                      label: "Student",
                      selected: controller.selectedRole == "student",
                      onTap: () => controller.selectRole("student"),
                    ),

                  ],
                ),

                const Spacer(),

                AppPrimaryButton(
                  height: r.hp(6),
                  title: "Continue",
                  enabled: controller.selectedRole != null,
                  onTap: controller.continueFlow,
                ),

                SizedBox(height: r.hp(10)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _roleCard({
    required Responsive r,
    required String image,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [

          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: selected ? r.wp(34) : r.wp(32),
            height: selected ? r.wp(34) : r.wp(32),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),

              border: Border.all(
                color: selected
                    ? const Color(0xFFC3AD00)
                    : Colors.transparent,
                width: 2,
              ),

              boxShadow: selected
                  ? [
                BoxShadow(
                  color: const Color(0xFFC3AD00)
                      .withValues(alpha: 0.35),
                  blurRadius: 16,
                  spreadRadius: 1,
                )
              ]
                  : [],
            ),

            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                image,
                fit: BoxFit.cover,
              ),
            ),
          ),

          SizedBox(height: r.hp(1.2)),

          Text(
            label,
            style: AppTextStyles.body.copyWith(
              fontSize: r.sp(18),
            ),
          ),
        ],
      ),
    );
  }
}