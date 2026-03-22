import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constant/app_colors.dart';
import '../constant/app_textstyle.dart';

class AppConfirmDialog extends StatelessWidget {

  final String title;
  final String message;
  final String confirmText;
  final VoidCallback onConfirm;

  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.confirmText = "Confirm",
  });

  @override
  Widget build(BuildContext context) {

    return Dialog(

      backgroundColor: AppColors.lightGrey,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// TITLE
            Text(
              title,
              style: AppTextStyles.title,
            ),

            const SizedBox(height: 12),

            /// MESSAGE
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),

            const SizedBox(height: 20),

            /// BUTTONS
            Row(
              children: [

                /// CANCEL
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: const Text("Cancel"),
                  ),
                ),

                const SizedBox(width: 12),

                /// CONFIRM
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      onConfirm();
                    },
                    child: Text(confirmText),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}