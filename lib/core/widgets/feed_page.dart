import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'profile_header.dart';

class FeedPage<T> extends StatelessWidget {
  final Listenable listenable;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(BuildContext context) headerBuilder;
  final bool Function() isLoading;
  final bool Function() hasError;
  final String errorText;
  final String emptyText;
  final List<T> Function() items;
  final double itemGap;
  final Widget Function(BuildContext context, T item) itemBuilder;

  const FeedPage({
    super.key,
    required this.listenable,
    required this.onRefresh,
    required this.headerBuilder,
    required this.isLoading,
    required this.hasError,
    required this.errorText,
    required this.emptyText,
    required this.items,
    required this.itemGap,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.homePrimary,
      onRefresh: onRefresh,
      child: ListenableBuilder(
        listenable: listenable,
        builder: (context, _) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppDimens.homeScreenPadding,
              AppDimens.homeScreenPadding,
              AppDimens.homeScreenPadding,
              AppDimens.homeListBottomPadding,
            ),
            children: [
              const ProfileHeader(),
              const SizedBox(height: 20),
              ...headerBuilder(context),
              ..._buildContent(context),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    if (isLoading()) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.homePrimary),
          ),
        ),
      ];
    }

    if (hasError()) {
      return [
        GestureDetector(
          onTap: onRefresh,
          child: Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Text(errorText, textAlign: TextAlign.center),
          ),
        ),
      ];
    }

    final list = items();
    if (list.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Text(emptyText, textAlign: TextAlign.center),
        ),
      ];
    }

    return [
      for (final item in list) ...[
        itemBuilder(context, item),
        SizedBox(height: itemGap),
      ],
    ];
  }
}
