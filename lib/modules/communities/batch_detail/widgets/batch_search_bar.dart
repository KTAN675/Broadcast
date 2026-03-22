import 'package:flutter/material.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';

/// Search bar that owns its own TextEditingController and FocusNode.
/// Must live OUTSIDE GetBuilder so controller rebuilds don't reset the field.
class BatchSearchBar extends StatefulWidget {
  final Function(String) onChanged;
  final VoidCallback onClear;

  const BatchSearchBar({
    super.key,
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<BatchSearchBar> createState() => _BatchSearchBarState();
}

class _BatchSearchBarState extends State<BatchSearchBar> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      final hasText = _textController.text.isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clear() {
    _textController.clear();
    _focusNode.unfocus();
    widget.onClear();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _textController,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: "Search by name, ERP ID or standard...",
        hintStyle: AppTextStyles.caption.copyWith(color: AppColors.grey),
        prefixIcon: const Icon(Icons.search, color: AppColors.grey, size: 20),
        suffixIcon: _hasText
            ? GestureDetector(
          onTap: _clear,
          child: const Icon(Icons.close, color: AppColors.grey, size: 18),
        )
            : null,
        filled: true,
        fillColor: AppColors.lightGrey,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
          const BorderSide(color: AppColors.chatPrimary, width: 1.5),
        ),
      ),
    );
  }
}