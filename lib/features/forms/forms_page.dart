import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../home/widgets/home_header.dart';
import 'complaint_screen.dart';
import 'widgets/form_option_card.dart';

class FormsPage extends StatefulWidget {
  const FormsPage({super.key});

  @override
  State<FormsPage> createState() => _FormsPageState();
}

class _FormsPageState extends State<FormsPage> {
  bool _isHistorySelected = false;
  bool _isCnapSelected = false;
  bool _isSurveysSelected = false;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              AnimatedBuilder(
                animation: ProfileController.instance,
                builder: (context, _) {
                  final profile = ProfileController.instance;
                  return HomeHeader(
                    userName: profile.name,
                    avatar: profile.avatar,
                    onNotificationsTap: () {},
                    onAvatarTap: () =>
                        Navigator.pushNamed(context, AppRoutes.usersettings),
                  );
                },
              ),
              const SizedBox(height: 20),
              _HistoryButton(
                isSelected: _isHistorySelected,
                onTap: () =>
                    setState(() => _isHistorySelected = !_isHistorySelected),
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
              const SizedBox(height: 16),
              FormOptionCard(
                iconAsset: AppAssets.formCnap,
                title: AppStrings.formsCnapTitle,
                description: AppStrings.formsCnapDescription,
                isSelected: _isCnapSelected,
                onTap: () =>
                    setState(() => _isCnapSelected = !_isCnapSelected),
              ),
              const SizedBox(height: 16),
              FormOptionCard(
                iconAsset: AppAssets.formSurveys,
                title: AppStrings.formsSurveysTitle,
                description: AppStrings.formsSurveysDescription,
                isSelected: _isSurveysSelected,
                onTap: () =>
                    setState(() => _isSurveysSelected = !_isSurveysSelected),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({
    required this.isSelected,
    required this.onTap,
  });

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
