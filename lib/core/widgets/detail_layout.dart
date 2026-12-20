import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'bookmark_button.dart';

class DetailLayout extends StatelessWidget {
  final Widget image;
  final double imageAspectRatio;
  final bool saved;
  final VoidCallback onSaveTap;
  final String title;
  final String body;
  final String? date;
  final Widget? subtitle;
  final Widget? footer;

  const DetailLayout({
    super.key,
    required this.image,
    required this.imageAspectRatio,
    required this.saved,
    required this.onSaveTap,
    required this.title,
    required this.body,
    this.date,
    this.subtitle,
    this.footer,
  });

  static const double _buttonSize = 44;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      appBar: AppBar(
        backgroundColor: AppColors.homeBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.homePrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Stack(
              children: [
                Column(
                  children: [
                    AspectRatio(aspectRatio: imageAspectRatio, child: image),
                    const SizedBox(height: _buttonSize / 2),
                  ],
                ),
                Positioned(
                  right: 12,
                  bottom: 0,
                  child: BookmarkButton(
                    saved: saved,
                    onTap: onSaveTap,
                    size: _buttonSize,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.homeScreenPadding,
                8,
                AppDimens.homeScreenPadding,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (date != null)
                    Text(
                      date!,
                      style: const TextStyle(color: Colors.black, fontSize: 15),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.homePrimary,
                      fontSize: 28,
                      height: 1.1,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 16),
                    subtitle!,
                  ],
                  const SizedBox(height: 22),
                  Text(
                    body,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      height: 1.25,
                    ),
                  ),
                  if (footer != null) ...[const SizedBox(height: 16), footer!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailEmpty extends StatelessWidget {
  const DetailEmpty({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: AppColors.homeBackground);
}
