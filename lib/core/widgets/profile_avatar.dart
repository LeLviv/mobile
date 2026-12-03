import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.size,
    this.avatar,
    this.avatarUrl,
    this.shadow = false,
    this.imagePadding = 0,
    this.shadowFraction = 1.0,
  });

  final double size;
  final File? avatar;
  final String? avatarUrl;
  final bool shadow;
  final double imagePadding;
  final double shadowFraction;

  Widget _buildAvatarImage() {
    Widget fallback() => SvgPicture.asset(
          AppAssets.avatar,
          width: size,
          height: size,
        );

    if (avatar != null) {
      return ClipOval(
        child: Image.file(
          avatar!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback(),
        ),
      );
    }

    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback(),
        ),
      );
    }

    return fallback();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (shadow)
            Container(
              width: size * shadowFraction,
              height: size * shadowFraction,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.homeShadow,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          Padding(
            padding: EdgeInsets.all(size * imagePadding),
            child: _buildAvatarImage(),
          ),
        ],
      ),
    );
  }
}
