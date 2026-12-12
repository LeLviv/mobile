import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';

class Picked<T> {
  final T? value;
  const Picked(this.value);
}

Future<Picked<T>?> showOptionsSheet<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T? selected,
}) {
  return showModalBottomSheet<Picked<T>>(
    context: context,
    backgroundColor: AppColors.homeCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(color: AppColors.homePrimary, fontSize: 22),
          ),
          const SizedBox(height: 8),
          for (final entry in options.entries)
            ListTile(
              title: Text(entry.value),
              trailing: entry.key == selected
                  ? const Icon(Icons.check, color: AppColors.homePrimary)
                  : null,
              onTap: () => Navigator.pop(context, Picked<T>(entry.key)),
            ),
          ListTile(
            title: const Text(
              AppStrings.eventsReset,
              style: TextStyle(color: AppColors.homePrimary),
            ),
            onTap: () => Navigator.pop(context, Picked<T>(null)),
          ),
        ],
      ),
    ),
  );
}
