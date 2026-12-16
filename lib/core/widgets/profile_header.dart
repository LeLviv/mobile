import 'package:material_ui/material_ui.dart';

import '../../features/home/widgets/home_header.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import '../profile/profile_controller.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileController.instance,
      builder: (context, _) {
        final profile = ProfileController.instance;
        return HomeHeader(
          userName: profile.name.isEmpty
              ? AppStrings.settingsDefaultName
              : profile.name,
          avatar: profile.avatar,
          avatarUrl: profile.avatarUrl,
          onNotificationsTap: () {},
          onAvatarTap: () =>
              Navigator.pushNamed(context, AppRoutes.usersettings),
        );
      },
    );
  }
}
