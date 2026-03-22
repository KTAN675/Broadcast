import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constant/app_colors.dart';
import '../../constant/app_textstyle.dart';

class AuthInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final int? maxLength;
  final bool isDatePicker;
  final bool readOnly;
  final Function(DateTime)? onDateSelected;

  const AuthInputField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.isDatePicker = false,
    this.readOnly = false,
    this.onDateSelected,
  });

  Future<void> _selectDate(BuildContext context) async {
    DateTime now = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 10),
      firstDate: DateTime(1950),
      lastDate: now,
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy/MM/dd').format(picked);

      if (onDateSelected != null) {
        onDateSelected!(picked);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly || isDatePicker,
      onTap: isDatePicker ? () => _selectDate(context) : null,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: const TextStyle(color: AppColors.white),

      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.caption,
        counterText: "",

        suffixIcon: isDatePicker
            ? const Icon(Icons.calendar_today,
            color: AppColors.grey, size: 18)
            : null,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.grey,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}