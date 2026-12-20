import 'package:material_ui/material_ui.dart';

import '../../../core/payment/money_date_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../models/parking_lot.dart';

/// Expandable white pill selector for choosing a Lviv municipal parking lot.
///
/// Matches Figma `Component 57` in collapsed, expanded, and selected states,
/// and supports a locked/read-only state (`enabled: false`) without chevron
/// for active parking sessions (`Component 61`).
class ParkingLotDropdown extends StatefulWidget {
  final List<ParkingLot> lots;
  final ParkingLot? selectedLot;
  final String? lockedDisplayName;
  final bool enabled;
  final bool isLoading;
  final String hintText;
  final ValueChanged<ParkingLot>? onSelected;

  const ParkingLotDropdown({
    super.key,
    required this.lots,
    this.selectedLot,
    this.lockedDisplayName,
    this.enabled = true,
    this.isLoading = false,
    this.hintText = 'оберіть паркувальний майданчик',
    this.onSelected,
  });

  @override
  State<ParkingLotDropdown> createState() => _ParkingLotDropdownState();
}

class _ParkingLotDropdownState extends State<ParkingLotDropdown> {
  static const _containerRadius = 24.0;
  static const _listMaxHeight = 220.0;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  bool _isExpanded = false;
  String _searchQuery = '';

  @override
  void didUpdateWidget(covariant ParkingLotDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _isExpanded) {
      _isExpanded = false;
      _resetSearch();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _resetSearch() {
    _searchController.clear();
    _searchQuery = '';
  }

  void _toggleExpanded() {
    if (!widget.enabled) return;
    setState(() {
      _isExpanded = !_isExpanded;
      if (!_isExpanded) {
        _resetSearch();
      }
    });
    if (!_isExpanded) {
      FocusScope.of(context).unfocus();
    }
  }

  void _selectLot(ParkingLot lot) {
    FocusScope.of(context).unfocus();
    setState(() {
      _isExpanded = false;
      _resetSearch();
    });
    widget.onSelected?.call(lot);
  }

  List<ParkingLot> get _filteredLots {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return widget.lots;

    return widget.lots.where((lot) {
      final displayName = lot.displayName.toLowerCase();
      final street = lot.street.toLowerCase();
      final locator = lot.locator?.toLowerCase() ?? '';
      final zoneText = 'зона ${lot.zone}';
      return displayName.contains(query) ||
          street.contains(query) ||
          locator.contains(query) ||
          zoneText.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return _buildLockedPill();
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: _isExpanded ? _buildExpandedContainer() : _buildCollapsedPill(),
    );
  }

  Widget _buildLockedPill() {
    final label =
        widget.lockedDisplayName ??
        widget.selectedLot?.displayName ??
        widget.hintText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(_containerRadius),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.homeBodyText,
          fontSize: 17,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildCollapsedPill() {
    final hasSelection = widget.selectedLot != null;
    final label = widget.selectedLot?.displayName ?? widget.hintText;

    return Material(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(_containerRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _toggleExpanded,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: hasSelection
                        ? AppColors.homeBodyText
                        : AppColors.hint,
                    fontSize: 17,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (widget.isLoading && widget.lots.isEmpty)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.homePrimary,
                  ),
                )
              else
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 26,
                  color: hasSelection ? AppColors.homeBodyText : AppColors.hint,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContainer() {
    final filteredLots = _filteredLots;
    final headerText = widget.selectedLot?.displayName ?? widget.hintText;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(_containerRadius),
        border: Border.all(
          color: AppColors.mapDivider,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleExpanded,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        headerText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.homeBodyText,
                          fontSize: 17,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.remove_rounded,
                      size: 24,
                      color: AppColors.homeBodyText,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: _buildSearchField(),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.mapDivider,
          ),
          if (widget.isLoading && widget.lots.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.homePrimary,
                  ),
                ),
              ),
            )
          else if (filteredLots.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Text(
                widget.lots.isEmpty
                    ? 'Немає доступних майданчиків'
                    : 'Майданчик не знайдено',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mapStopLabelInactive,
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _listMaxHeight),
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: filteredLots.length > 5,
                child: ListView.separated(
                  controller: _scrollController,
                  primary: false,
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: filteredLots.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    thickness: 1,
                    indent: 18,
                    endIndent: 18,
                    color: AppColors.mapDivider,
                  ),
                  itemBuilder: (context, index) {
                    final lot = filteredLots[index];
                    final isSelected = widget.selectedLot?.id == lot.id;
                    return _ParkingLotRow(
                      lot: lot,
                      isSelected: isSelected,
                      onTap: () => _selectLot(lot),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.mapFilterInputFill,
        borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 18,
            color: AppColors.hint,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                color: AppColors.homeBodyText,
                fontSize: 15,
                height: 1.2,
              ),
              decoration: const InputDecoration(
                filled: false,
                isDense: true,
                hintText: 'пошук вулиці...',
                hintStyle: TextStyle(
                  color: AppColors.hint,
                  fontSize: 15,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () => setState(_resetSearch),
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.mapStopLabelInactive,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ParkingLotRow extends StatelessWidget {
  final ParkingLot lot;
  final bool isSelected;
  final VoidCallback onTap;

  const _ParkingLotRow({
    required this.lot,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.homeCard : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lot.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.homeBodyText,
                        fontSize: 17,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Зона ${lot.zone} • ${formatKopiyok(lot.hourlyRateKopiyok)}/год',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.mapStopLabelInactive,
                        fontSize: 13.5,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: AppColors.homePrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
