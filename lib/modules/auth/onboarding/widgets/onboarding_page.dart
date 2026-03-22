import 'package:flutter/material.dart';
import '../../../../constant/app_textstyle.dart';

class OnboardingPage extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;

  const OnboardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(), // PageView handles swipe
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 60),

            // Image placement — completely unchanged
           Image.asset(
                image,
                height: 260,
              ),


            const SizedBox(height: 40),

            Text(
              title,
              style: AppTextStyles.headingLarge.copyWith(fontSize: 40),
            ),

            const SizedBox(height: 16),

            Text(
              subtitle,
              style: AppTextStyles.body.copyWith(
                fontSize: 24,
                fontStyle: FontStyle.italic,
              ),
            ),

          ],
        ),
      ),
    );
  }
}