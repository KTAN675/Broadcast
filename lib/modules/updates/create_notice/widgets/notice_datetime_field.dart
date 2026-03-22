import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';

class NoticeDateTimeField extends StatelessWidget {

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;

  const NoticeDateTimeField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return TextField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: AppColors.lightGrey,
        suffixIcon: Icon(icon, color: AppColors.chatPrimary),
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
          borderSide: const BorderSide(color: AppColors.chatPrimary, width: 1.5),
        ),
      ),
    );
  }
}