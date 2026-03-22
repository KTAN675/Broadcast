import 'package:flutter/material.dart';
import '../../constant/app_colors.dart';
import '../../constant/app_textstyle.dart';

class AuthDropdownField extends StatelessWidget {

  final String hint;
  final String? value;
  final List<String> items;
  final Function(String) onChanged;

  const AuthDropdownField({
    super.key,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: AppColors.background,
      iconEnabledColor: AppColors.primaryDark,
      style: const TextStyle(color: AppColors.white),

      hint: Text(
        hint,
        style: AppTextStyles.caption,
      ),

      items: items
          .map(
            (e) => DropdownMenuItem(
          value: e,
          child: Text(
            e,
            style: const TextStyle(color: AppColors.white),
          ),
        ),
      )
          .toList(),

      onChanged: (v) => onChanged(v!),

      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryDark,
            width: 1,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryDark,
            width: 1.2,
          ),
        ),

        filled: true,
        fillColor: Colors.transparent,
      ),
    );
  }
}