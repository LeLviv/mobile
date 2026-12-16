import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_dimens.dart';
import 'package:mobile/core/theme/app_scale.dart';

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
    final s = AppScale(context);

    return Container(
      width: double.infinity,
      constraints: maxHeight != null
          ? BoxConstraints(maxHeight: maxHeight!)
          : null,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            s.w(0.03),
            AppDimens.screenPadding,
            bottomPadding ?? s.w(0.04),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.loginAccent.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
