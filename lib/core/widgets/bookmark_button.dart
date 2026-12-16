import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';

class BookmarkButton extends StatelessWidget {
  final bool saved;
  final VoidCallback onTap;
  final double size;

  const BookmarkButton({
    super.key,
    required this.saved,
    required this.onTap,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.homePrimary,
          shape: BoxShape.circle,
        ),
        child: SvgPicture.asset(
          saved ? AppAssets.bookmarkFilled : AppAssets.bookmark,
          width: size * 0.39,
          height: size * 0.5,
        ),
      ),
    );
  }
}
