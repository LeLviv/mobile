import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../models/vehicle.dart';

enum VehicleExpandedTab { none, fines, parking }

String formatUkrainianLicensePlate(String plate) {
  final trimmed = plate.trim();
  final compact = trimmed.replaceAll(RegExp(r'[\s-]+'), '');
  final standardUa = RegExp(
    r'^([A-Za-zА-Яа-яІіЇїЄєҐґ]{2})(\d{4})([A-Za-zА-Яа-яІіЇїЄєҐґ]{2})$',
  );
  final match = standardUa.firstMatch(compact);
  if (match != null) {
    return '${match.group(1)!.toUpperCase()} ${match.group(2)!} ${match.group(3)!.toUpperCase()}';
  }
  return trimmed.toUpperCase();
}

class VehicleCard extends StatefulWidget {
  final Vehicle vehicle;
  final VoidCallback? onDelete;
  final VoidCallback? onPhotoTap;
  final bool isBusy;
  final VehicleExpandedTab? expandedTab;
  final ValueChanged<VehicleExpandedTab>? onExpandedTabChanged;
  final Widget Function(Vehicle vehicle)? finesPanelBuilder;
  final Widget Function(Vehicle vehicle)? parkingPanelBuilder;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onDelete,
    this.onPhotoTap,
    this.isBusy = false,
    this.expandedTab,
    this.onExpandedTabChanged,
    this.finesPanelBuilder,
    this.parkingPanelBuilder,
  });

  @override
  State<VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends State<VehicleCard> {
  static const _uaFlagBlue = Color(0xFF0057B7);
  static const _uaFlagYellow = Color(0xFFFFD700);
  static const _cardRadius = 24.0;
  static const _topSectionHeight = 148.0;
  static const _actionButtonSize = 34.0;

  VehicleExpandedTab _internalExpandedTab = VehicleExpandedTab.none;

  VehicleExpandedTab get _activeTab =>
      widget.expandedTab ?? _internalExpandedTab;

  void _toggleTab(VehicleExpandedTab tab) {
    final next = _activeTab == tab ? VehicleExpandedTab.none : tab;
    if (widget.expandedTab == null) {
      setState(() => _internalExpandedTab = next);
    }
    widget.onExpandedTabChanged?.call(next);
  }

  String get _displayLabel {
    final label = widget.vehicle.label?.trim();
    return (label != null && label.isNotEmpty) ? label : 'Моє авто';
  }

  Future<void> _confirmAndDelete() async {
    if (widget.isBusy || widget.onDelete == null) return;

    final formattedPlate = formatUkrainianLicensePlate(
      widget.vehicle.licensePlate,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.homeCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.eventsCardRadius),
        ),
        title: const Text(
          'Видалити авто?',
          style: TextStyle(
            color: AppColors.homePrimary,
            fontSize: 24,
          ),
        ),
        content: Text(
          '$_displayLabel ($formattedPlate)',
          style: const TextStyle(
            color: AppColors.homeBodyText,
            fontSize: 18,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Скасувати',
              style: TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 18,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Видалити',
              style: TextStyle(
                color: AppColors.homePrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onDelete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTab = _activeTab;
    final formattedPlate = formatUkrainianLicensePlate(
      widget.vehicle.licensePlate,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.mapShadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _topSectionHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 44,
                  child: _VehiclePhotoPlaceholder(
                    onTap: widget.onPhotoTap,
                  ),
                ),
                Expanded(
                  flex: 56,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _displayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.homeBodyText,
                            fontSize: 21,
                            height: 1.1,
                          ),
                        ),
                        _LicensePlateBadge(
                          plateText: formattedPlate,
                          flagBlue: _uaFlagBlue,
                          flagYellow: _uaFlagYellow,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _CardActionButton(
                              size: _actionButtonSize,
                              tooltip: 'Видалити авто',
                              filled: true,
                              activeColor: AppColors.homePrimary,
                              disabled: widget.isBusy || widget.onDelete == null,
                              onTap: _confirmAndDelete,
                              icon: Icons.close_rounded,
                            ),
                            const SizedBox(width: 8),
                            _CardActionButton(
                              size: _actionButtonSize,
                              tooltip: 'Штрафи',
                              filled: activeTab == VehicleExpandedTab.fines,
                              activeColor: AppColors.homePrimary,
                              onTap: () => _toggleTab(VehicleExpandedTab.fines),
                              icon: Icons.priority_high_rounded,
                            ),
                            const SizedBox(width: 8),
                            _CardActionButton(
                              size: _actionButtonSize,
                              tooltip: 'Паркування',
                              filled: activeTab == VehicleExpandedTab.parking,
                              activeColor: AppColors.homePrimary,
                              onTap: () =>
                                  _toggleTab(VehicleExpandedTab.parking),
                              icon: Icons.local_parking_rounded,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: activeTab == VehicleExpandedTab.none
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.mapDivider,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: _buildExpandedContent(activeTab),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(VehicleExpandedTab tab) {
    switch (tab) {
      case VehicleExpandedTab.fines:
        return widget.finesPanelBuilder?.call(widget.vehicle) ??
            const _ExpandedPlaceholder();
      case VehicleExpandedTab.parking:
        return widget.parkingPanelBuilder?.call(widget.vehicle) ??
            const _ExpandedPlaceholder();
      case VehicleExpandedTab.none:
        return const SizedBox.shrink();
    }
  }
}

class _VehiclePhotoPlaceholder extends StatelessWidget {
  final VoidCallback? onTap;

  const _VehiclePhotoPlaceholder({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.fieldSolid,
                  AppColors.homeSun.withValues(alpha: 0.72),
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.directions_car_filled_rounded,
                size: 56,
                color: AppColors.homePrimary.withValues(alpha: 0.45),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Material(
              color: AppColors.fieldFill,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.homePrimary, width: 1.2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: 18,
                    color: AppColors.homePrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LicensePlateBadge extends StatelessWidget {
  final String plateText;
  final Color flagBlue;
  final Color flagYellow;

  const _LicensePlateBadge({
    required this.plateText,
    required this.flagBlue,
    required this.flagYellow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
        border: Border.all(
          color: AppColors.homePrimary,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(1.5),
                child: SizedBox(
                  width: 18,
                  height: 11,
                  child: Column(
                    children: [
                      Expanded(child: ColoredBox(color: flagBlue)),
                      Expanded(child: ColoredBox(color: flagYellow)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'UA',
                style: TextStyle(
                  color: AppColors.homeBodyText,
                  fontSize: 9,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                plateText,
                maxLines: 1,
                style: const TextStyle(
                  color: AppColors.homeBodyText,
                  fontSize: 19,
                  height: 1.05,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  final double size;
  final String tooltip;
  final bool filled;
  final bool disabled;
  final Color activeColor;
  final VoidCallback? onTap;
  final IconData icon;

  const _CardActionButton({
    required this.size,
    required this.tooltip,
    required this.filled,
    required this.activeColor,
    required this.onTap,
    required this.icon,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = filled
        ? (disabled ? AppColors.mapApplyDisabled : activeColor)
        : Colors.transparent;
    final fgColor = filled
        ? AppColors.homeOnPrimary
        : (disabled
              ? AppColors.homeBodyText.withValues(alpha: 0.35)
              : AppColors.homeBodyText);
    final borderColor = filled
        ? Colors.transparent
        : (disabled
              ? AppColors.homeBodyText.withValues(alpha: 0.35)
              : AppColors.homeBodyText);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bgColor,
        shape: CircleBorder(
          side: BorderSide(
            color: borderColor,
            width: filled ? 0 : 1.6,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled ? null : onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: 20,
              color: fgColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandedPlaceholder extends StatelessWidget {
  const _ExpandedPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Text(
          'Завантаження...',
          style: TextStyle(
            color: AppColors.homePrimary,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
