import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class SettingsSection extends StatelessWidget {

  final List<Widget> children;

  const SettingsSection({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: List.generate(
          children.length,
              (index) {

            return Column(
              children: [

                children[index],

                if (index != children.length - 1)
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: .08),
                  )
              ],
            );
          },
        ),
      ),
    );
  }
}