import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_textstyle.dart';
import 'subject_filter_sheet.dart';

class CommunitiesHeader extends StatelessWidget {
  const CommunitiesHeader({super.key});

  @override
  Widget build(BuildContext context) {

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        Text(
          "Your Batches",
          style: AppTextStyles.title,
        ),

        IconButton(
          icon: const Icon(
            Icons.filter_alt_outlined,
            color: Colors.white,
          ),

          onPressed: () {

            Get.bottomSheet(
              const SubjectFilterSheet(),
              isScrollControlled: true,
            );

          },
        )
      ],
    );
  }
}