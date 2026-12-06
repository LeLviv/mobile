import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

enum AppMessageVariant { standard, errorThreePaws }

/// Displays a centered message dialog matching the app's card design.
Future<void> showAppMessage(
  BuildContext context,
  String message, {
  AppMessageVariant variant = AppMessageVariant.standard,
  Duration duration = const Duration(seconds: 3),
}) {
  Timer? timer;

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    barrierDismissible: true,
    builder: (dialogContext) {
      timer ??= Timer(duration, () {
        if (!dialogContext.mounted) return;
        if (ModalRoute.of(dialogContext)?.isCurrent == true) {
          Navigator.of(dialogContext).pop();
        }
      });

      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.messageMarginH,
          ),
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {
                if (!dialogContext.mounted) return;
                if (ModalRoute.of(dialogContext)?.isCurrent == true) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: AppMessageCard(message: message, variant: variant),
            ),
          ),
        ),
      );
    },
  ).then((_) => timer?.cancel());
}

class AppMessageCard extends StatelessWidget {
  const AppMessageCard({
    super.key,
    required this.message,
    this.variant = AppMessageVariant.standard,
  });

  final String message;
  final AppMessageVariant variant;

  Widget _buildPaw({required double size, double angle = 0}) {
    return Transform.rotate(
      angle: angle,
      child: SvgPicture.asset(
        AppAssets.paw,
        width: size,
        height: size,
        colorFilter: const ColorFilter.mode(
          AppColors.homePrimary,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  List<Widget> _buildPaws() {
    switch (variant) {
      case AppMessageVariant.standard:
        return [
          Positioned(
            top: AppDimens.messagePawInset,
            left: AppDimens.messagePawInset,
            child: _buildPaw(size: AppDimens.messagePawSize * 0.85),
          ),
          Positioned(
            bottom: AppDimens.messagePawInset,
            right: AppDimens.messagePawInset,
            child: _buildPaw(
              size: AppDimens.messagePawSize * 1.1,
              angle: math.pi,
            ),
          ),
        ];
      case AppMessageVariant.errorThreePaws:
        return [
          Positioned(
            top: AppDimens.messagePawInset + 4,
            left: AppDimens.messagePawInset,
            child: _buildPaw(size: AppDimens.messagePawSize * 1.05),
          ),
          Positioned(
            bottom: AppDimens.messagePawInset,
            right: AppDimens.messagePawInset + AppDimens.messagePawSize * 1.35,
            child: _buildPaw(
              size: AppDimens.messagePawSize * 0.85,
              angle: math.pi,
            ),
          ),
          Positioned(
            bottom: AppDimens.messagePawInset + 18,
            right: AppDimens.messagePawInset,
            child: _buildPaw(
              size: AppDimens.messagePawSize * 1.15,
              angle: math.pi,
            ),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimens.messageMaxWidth,
        minHeight: AppDimens.messageMinHeight,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.homeCard,
          borderRadius: BorderRadius.circular(AppDimens.messageRadius),
          border: Border.all(
            color: AppColors.homePrimary,
            width: AppDimens.messageBorderWidth,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ..._buildPaws(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal:
                    AppDimens.messagePaddingH + AppDimens.messagePawSize,
                vertical:
                    AppDimens.messagePaddingV + AppDimens.messagePawSize * 0.5,
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.homePrimary,
                  fontSize: AppDimens.messageFontSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
