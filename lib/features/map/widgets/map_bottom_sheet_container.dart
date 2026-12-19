import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';

class MapBottomSheetContainer extends StatelessWidget {
  const MapBottomSheetContainer({
    super.key,
    required this.children,
    this.maxHeight,
    this.bottomPadding,
  });

  final List<Widget> children;
  final double? maxHeight;
  final double? bottomPadding;

  @override
  Widget build(BuildContext context) {
    final resolvedBottomPadding =
        bottomPadding ??
        AppDimens.mapSheetPaddingBottom + MediaQuery.paddingOf(context).bottom;

    return Container(
      constraints: maxHeight != null
          ? BoxConstraints(maxHeight: maxHeight!)
          : null,
      padding: EdgeInsets.fromLTRB(
        AppDimens.mapSheetPaddingH,
        AppDimens.mapSheetPaddingTop,
        AppDimens.mapSheetPaddingH,
        resolvedBottomPadding,
      ),
      decoration: const BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.mapSheetRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppDimens.mapSheetHandleWidth,
            height: AppDimens.mapSheetHandleHeight,
            decoration: BoxDecoration(
              color: AppColors.homePrimary,
              borderRadius: BorderRadius.circular(
                AppDimens.mapSheetHandleRadius,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.homeShadow,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.spaceM),
          ...children,
        ],
      ),
    );
  }
}
