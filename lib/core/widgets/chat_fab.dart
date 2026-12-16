import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../constants/app_assets.dart';
import '../constants/app_routes.dart';
import '../dev_tools/dev_menu_sheet.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

class ChatFab extends StatelessWidget {
  const ChatFab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.homeFabSize,
      height: AppDimens.homeFabSize,
      decoration: const BoxDecoration(
        color: AppColors.homePrimary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.homeShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.pushNamed(context, AppRoutes.chatbot),
          onLongPress: AppConfig.isDev ? () => showDevMenu(context) : null,
          child: Center(
            child: SvgPicture.asset(
              AppAssets.chatPaw,
              width: AppDimens.homeFabSize * 0.9,
              height: AppDimens.homeFabSize * 0.9,
            ),
          ),
        ),
      ),
    );
  }
}
