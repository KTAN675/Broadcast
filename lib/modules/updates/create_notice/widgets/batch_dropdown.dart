import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';
import '../../../../data/models/batch_model.dart';

class SingleBatchDropdown extends StatelessWidget {

  final BatchModel? selectedBatch;
  final List<BatchModel> batches;
  final Function(BatchModel) onChanged;

  const SingleBatchDropdown({
    super.key,
    required this.selectedBatch,
    required this.batches,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.chatPrimary.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<BatchModel>(
          value: selectedBatch,
          dropdownColor: AppColors.lightGrey,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.chatPrimary),
          items: batches.map((batch) {
            return DropdownMenuItem(
              value: batch,
              child: Text(
                batch.name,
                style: const TextStyle(color: Colors.white),
              ),
            );
          }).toList(),
          onChanged: (batch) {
            if (batch != null) onChanged(batch);
          },
        ),
      ),
    );
  }
}

class MultiBatchSelector extends StatelessWidget {

  final List<BatchModel> batches;
  final List<int> selectedBatchIds;
  final Function(int) onToggle;

  const MultiBatchSelector({
    super.key,
    required this.batches,
    required this.selectedBatchIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: batches.map((batch) {

        final isSelected = selectedBatchIds.contains(batch.id);

        return CheckboxListTile(
          value: isSelected,
          title: Text(
            batch.name,
            style: const TextStyle(color: Colors.white),
          ),
          activeColor: AppColors.chatPrimary, // was Colors.yellow
          checkColor: Colors.black,
          onChanged: (_) => onToggle(batch.id),
        );

      }).toList(),
    );
  }
}