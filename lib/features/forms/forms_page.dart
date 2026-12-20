import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/feature_flags.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../home/widgets/home_header.dart';
import 'complaint_screen.dart';
import 'forms_history_screen.dart';
import 'surveys_screen.dart';
import 'widgets/form_option_card.dart';

class FormsPage extends StatefulWidget {
  const FormsPage({super.key});

  @override
  State<FormsPage> createState() => _FormsPageState();
}

class _FormsPageState extends State<FormsPage> {
  final bool _isHistorySelected = false;
  bool _isCnapSelected = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) => Container(
        color: AppColors.homeBackground,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              AppDimens.listBottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListenableBuilder(
                  listenable: ProfileController.instance,
                  builder: (context, _) {
                    final profile = ProfileController.instance;
                    return HomeHeader(
                      userName: profile.name,
                      avatar: profile.avatar,
                      avatarUrl: profile.avatarUrl,
                      onNotificationsTap: () {},
                      onAvatarTap: () =>
                          Navigator.pushNamed(context, AppRoutes.usersettings),
                    );
                  },
                ),
                const SizedBox(height: 20),
                _HistoryButton(
                  isSelected: _isHistorySelected,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FormsHistoryScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FormOptionCard(
                  iconAsset: AppAssets.formComplaints,
                  title: AppStrings.formsComplaintsTitle,
                  description: AppStrings.formsComplaintsDescription,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ComplaintScreen()),
                  ),
                ),
                if (FeatureFlags.showCnap) ...[
                  const SizedBox(height: 16),
                  FormOptionCard(
                    iconAsset: AppAssets.formCnap,
                    title: AppStrings.formsCnapTitle,
                    description: AppStrings.formsCnapDescription,
                    isSelected: _isCnapSelected,
                    onTap: () =>
                        setState(() => _isCnapSelected = !_isCnapSelected),
                  ),
                ],
                const SizedBox(height: 16),
                FormOptionCard(
                  iconAsset: AppAssets.formSurveys,
                  title: AppStrings.formsSurveysTitle,
                  description: AppStrings.formsSurveysDescription,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SurveysScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppDimens.fieldRadiusPill);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: isSelected
            ? Border.all(color: AppColors.homePrimary, width: 1.5)
            : null,
        boxShadow: const [
          BoxShadow(
            color: AppColors.homeShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: isSelected ? AppColors.homeBackground : AppColors.homePrimary,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            child: Text(
              AppStrings.formsHistoryButton,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected
                    ? AppColors.homePrimary
                    : AppColors.homeOnPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
