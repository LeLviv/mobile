import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';

class EventsSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const EventsSearchField({super.key, required this.onChanged});

  static const double _height = 44;
  static const double _iconSize = 30;
  static const double _iconRight = 20;
  static const double _fontSize = 15;

  @override
  Widget build(BuildContext context) {
    final noBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_height / 2),
      borderSide: BorderSide.none,
    );

    return SizedBox(
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: const InputDecorationTheme(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
              child: TextField(
                expands: true,
                minLines: null,
                maxLines: null,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(
                  fontSize: _fontSize,
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.homeCard,
                  hintText: AppStrings.eventsSearchHint,
                  hintStyle: const TextStyle(
                    color: AppColors.hint,
                    fontSize: _fontSize,
                  ),
                  contentPadding: const EdgeInsets.only(
                    left: 18,
                    right: _iconRight + _iconSize + 10,
                  ),
                  border: noBorder,
                  enabledBorder: noBorder,
                  focusedBorder: noBorder,
                  disabledBorder: noBorder,
                  errorBorder: noBorder,
                  focusedErrorBorder: noBorder,
                ),
              ),
            ),
          ),
          Positioned(
            right: _iconRight,
            top: 0,
            bottom: 0,
            child: Center(
              child: IgnorePointer(
                child: SvgPicture.asset(
                  AppAssets.searchIcon,
                  width: _iconSize,
                  height: _iconSize,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
