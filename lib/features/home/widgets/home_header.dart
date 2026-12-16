import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/feature_flags.dart';
import '../../../core/dev_tools/dev_menu_sheet.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/press_icon_button.dart';
import '../../../core/widgets/profile_avatar.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final File? avatar;
  final String? avatarUrl;
  final VoidCallback onAvatarTap;
  final VoidCallback onNotificationsTap;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.avatar,
    this.avatarUrl,
    required this.onAvatarTap,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onAvatarTap,
            onLongPress: AppConfig.isDev ? () => showDevMenu(context) : null,
            child: ProfileAvatar(
              size: AppDimens.avatarRadius * 2,
              avatar: avatar,
              avatarUrl: avatarUrl,
              shadow: true,
              shadowFraction: AppDimens.homeShadowCircleFraction,
              imagePadding: AppDimens.avatarImagePaddingFraction,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.homeHeaderGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.greeting,
                style: AppTextStyles.homeGreeting,
              ),
              Text(userName, style: AppTextStyles.homeUserName),
            ],
          ),
        ),
        if (FeatureFlags.showNotifications)
          Transform.translate(
            offset: const Offset(10, 0),
            child: PressIconButton(
              asset: AppAssets.bell,
              pressedAsset: AppAssets.bellPressed,
              size: AppDimens.homeBellRadius * 2,
              toggle: true,
              onTap: onNotificationsTap,
            ),
          ),
      ],
    );
  }
}
