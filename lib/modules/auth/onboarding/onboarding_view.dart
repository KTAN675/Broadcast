import 'package:broadcast/modules/auth/onboarding/widgets/onboarding_indicator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_images.dart';
import '../../../widgets/background/auth_background.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import 'onboarding_controller.dart';
import 'widgets/onboarding_page.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {

    return AuthBackground(
      child: GetBuilder<OnboardingController>(
        builder: (controller) {
          return Column(
            children: [

              Expanded(
                child: PageView(
                  controller: controller.pageController,
                  onPageChanged: controller.onPageChanged,
                  children: const [

                    OnboardingPage(
                      image: AppImages.onboarding1,
                      title: "Stay Connected\nWith Your Class",
                      subtitle:
                      "Easily Connect Teachers And Students On One Platform. Get Important Updates, Announcements, And Classroom Communication In One Place.",
                    ),

                    OnboardingPage(
                      image: AppImages.onboarding2,
                      title: "Share & Access\nStudy Material",
                      subtitle:
                      "Teachers Can Upload Notes, Assignments, And Study Resources While Students Can Quickly Access And Download Them Anytime, Anywhere.",
                    ),

                    OnboardingPage(
                      image: AppImages.onboarding3,
                      title: "Never Miss An\nUpdate",
                      subtitle:
                      "Receive Instant Notices, Reminders, And Important Alerts About Classes, Assignments, And Upcoming Activities So You Always Stay Informed.",
                    ),

                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    OnboardingIndicator(
                      currentPage: controller.currentPage,
                      totalPages: 3,
                    ),
                    SizedBox(
                      width: 106,
                      height: 42,
                      child: AppPrimaryButton(
                        title: "Next",
                        onTap: controller.nextPage,
                      ),
                    ),

                  ],
                ),
              )

            ],
          );
        },
      ),
    );
  }
}