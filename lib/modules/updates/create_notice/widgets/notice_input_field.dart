import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class NoticeInputField extends StatelessWidget {

  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const NoticeInputField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return TextField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,

      style: const TextStyle(color: Colors.white),

      decoration: InputDecoration(

        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),

        filled: true,
        fillColor: AppColors.lightGrey,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: .15)),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: .15)),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.chatPrimary),
        ),
      ),
    );
  }
}