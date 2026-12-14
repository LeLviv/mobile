import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/profile/profile_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../data/outages_repository.dart';
import '../models/outage_models.dart';

class _OutageStyle {
  static const double cardRadius = 28;
  static const EdgeInsets cardPadding = EdgeInsets.fromLTRB(18, 16, 18, 18);

  static const double titleSize = 34;

  static const double rowHeight = 52;
  static const double rowGap = 14;
  static const double rowRadius = 20;
  static const double rowBorder = 3;
  static const double rowPaddingH = 16;

  static const double timeSize = 24;
  static const double statusSize = 17;

  static const double iconSize = 28;

  static const double statusWidth = 90;
  static const double timeShift = 0;
}

class PowerOutagesSection extends StatefulWidget {
  const PowerOutagesSection({super.key});

  @override
  State<PowerOutagesSection> createState() => PowerOutagesSectionState();
}

class PowerOutagesSectionState extends State<PowerOutagesSection> {
  final _repository = OutagesRepository();
  late Future<OutageSchedule> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.fetch();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }

  Future<void> reload() {
    final future = _repository.fetch();
    setState(() => _future = future);
    return future.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileController.instance,
      builder: (context, _) {
        final groups = ProfileController.instance.outageGroups;

        if (groups.isEmpty) {
          return const _Message(AppStrings.outagesNoGroups);
        }

        return FutureBuilder<OutageSchedule>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return GestureDetector(
                onTap: reload,
                child: const _Message(AppStrings.outagesLoadError),
              );
            }
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.homePrimary,
                  ),
                ),
              );
            }

            final today = snapshot.data!.today;
            return Column(
              children: [
                for (final group in groups) ...[
                  PowerOutagesCard(
                    group: group,
                    slots: (today ?? const OutageDay({})).slotsFor(group),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(_OutageStyle.cardRadius),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.homePrimary, fontSize: 16),
      ),
    );
  }
}

class PowerOutagesCard extends StatelessWidget {
  final String group;
  final List<OutageSlot> slots;

  const PowerOutagesCard({super.key, required this.group, required this.slots});

  @override
  Widget build(BuildContext context) {
    const titleStyle = TextStyle(
      color: AppColors.homePrimary,
      fontSize: _OutageStyle.titleSize,
    );

    return Container(
      width: double.infinity,
      padding: _OutageStyle.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(_OutageStyle.cardRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(AppStrings.outagesTitle, style: titleStyle),
              ),
              Text(group, style: titleStyle),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < slots.length; i++) ...[
            _SlotRow(slot: slots[i]),
            if (i != slots.length - 1)
              const SizedBox(height: _OutageStyle.rowGap),
          ],
        ],
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  final OutageSlot slot;

  const _SlotRow({required this.slot});

  @override
  Widget build(BuildContext context) {
    final off = !slot.hasPower;
    final fg = off ? Colors.white : Colors.black;
    final iconColor = off ? Colors.white : AppColors.homePrimary;

    return Container(
      height: _OutageStyle.rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: _OutageStyle.rowPaddingH),
      decoration: BoxDecoration(
        color: off ? AppColors.homePrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(_OutageStyle.rowRadius),
        border: Border.all(
          color: AppColors.homePrimary,
          width: _OutageStyle.rowBorder,
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            off ? AppAssets.boltOff : AppAssets.bolt,
            width: _OutageStyle.iconSize,
            height: _OutageStyle.iconSize,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: _OutageStyle.timeShift),
              child: Text(
                slot.time.label,
                textAlign: TextAlign.center,
                style: TextStyle(color: fg, fontSize: _OutageStyle.timeSize),
              ),
            ),
          ),
          SizedBox(
            width: _OutageStyle.statusWidth,
            child: Text(
              off ? AppStrings.outagesNoPower : AppStrings.outagesHasPower,
              textAlign: TextAlign.right,
              style: TextStyle(color: fg, fontSize: _OutageStyle.statusSize),
            ),
          ),
        ],
      ),
    );
  }
}
