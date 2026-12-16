import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class SmartImage extends StatelessWidget {
  final String? asset;
  final String? url;

  const SmartImage({super.key, this.asset, this.url});

  static const _placeholder = ColoredBox(color: AppColors.hint);

  @override
  Widget build(BuildContext context) {
    if (asset != null) {
      return Image.asset(
        asset!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder,
      );
    }
    if (url != null) {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : _placeholder,
      );
    }
    return _placeholder;
  }
}
