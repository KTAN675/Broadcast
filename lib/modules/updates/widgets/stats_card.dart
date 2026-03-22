import 'package:broadcast/constant/app_gradients.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../constant/app_textstyle.dart';

class StatsCard extends StatelessWidget {

  final String title;
  final String value;
  final String icon;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),

      decoration: BoxDecoration(

        gradient: AppGradients.primaryGradient,

        borderRadius: BorderRadius.circular(12),

      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          /// LEFT SIDE (Icon + Title)

          Row(
            children: [

              SvgPicture.asset(
                icon,
                height: 32,
                colorFilter: const ColorFilter.mode(
                  Colors.black,
                  BlendMode.srcIn,
                ),
              ),

              const SizedBox(width: 14),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    title.split(" ")[0],
                    style: AppTextStyles.title.copyWith(
                      color: Colors.black,
                    ),
                  ),

                  Text(
                    title.split(" ")[1],
                    style: AppTextStyles.title.copyWith(
                      color: Colors.black,
                    ),
                  ),

                ],
              ),
            ],
          ),

          /// VALUE

          Text(
            value,
            style: AppTextStyles.headingLarge.copyWith(
              color: Colors.black,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),

        ],
      ),
    );
  }
}