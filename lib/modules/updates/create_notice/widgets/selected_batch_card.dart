import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class SelectedBatchCard extends StatelessWidget {

  final String batchName;

  const SelectedBatchCard({
    super.key,
    required this.batchName,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(

        gradient: LinearGradient(
          colors: [
            AppColors.chatPrimary.withValues(alpha: .25),
            Colors.transparent,
          ],
        ),

        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [

          Row(
            children: [

              const Icon(
                Icons.check_circle,
                color: AppColors.chatPrimary,
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  "Selected Batch",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),

              const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white,
              )
            ],
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),

              border: Border.all(
                color: AppColors.chatPrimary,
              ),
            ),

            child: Text(
              batchName,
              style: const TextStyle(
                color: AppColors.chatPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          )

        ],
      ),
    );
  }
}