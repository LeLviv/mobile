import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';

class LeoHeader extends StatelessWidget {
  const LeoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          AppAssets.leo,
          height: 350,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 4),
        const Text(
          AppStrings.chatTitle,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 34,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}