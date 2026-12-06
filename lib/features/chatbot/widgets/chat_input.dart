import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../data/api_chat_repository.dart';

class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bubble,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        inputFormatters: [
          LengthLimitingTextInputFormatter(ApiChatRepository.maxQueryLength),
        ],
        textInputAction: TextInputAction.send,
        onSubmitted: onSubmitted,
        style: const TextStyle(fontSize: 15, color: Colors.black),
        decoration: const InputDecoration(
          filled: true,
          fillColor: AppColors.bubble,
          hintText: AppStrings.chatInputHint,
          hintStyle: TextStyle(color: AppColors.hint, fontSize: 15),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        ),
      ),
    );
  }
}
