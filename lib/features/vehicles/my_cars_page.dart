import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_message.dart';
import '../../core/widgets/loading_dots.dart';
import '../../core/widgets/red_button.dart';
import '../fines/widgets/fine_lookup_sheet.dart';
import '../fines/widgets/vehicle_fines_panel.dart';
import '../parking/widgets/vehicle_parking_panel.dart';
import 'controller/vehicles_controller.dart';
import 'data/vehicles_repository.dart';
import 'data/vehicles_repository_factory.dart';
import 'models/vehicle.dart';
import 'widgets/add_vehicle_form.dart';
import 'widgets/vehicle_card.dart';

class MyCarsPage extends StatefulWidget {
  final VehiclesRepository? repository;
  final Widget Function(Vehicle vehicle)? finesPanelBuilder;
  final Widget Function(Vehicle vehicle)? parkingPanelBuilder;

  const MyCarsPage({
    super.key,
    this.repository,
    this.finesPanelBuilder,
    this.parkingPanelBuilder,
  });

  @override
  State<MyCarsPage> createState() => _MyCarsPageState();
}

class _MyCarsPageState extends State<MyCarsPage> {
  static const _maxVehicles = 10;
  static const _cardRadius = 24.0;
  static const _fallbackError = "Помилка з'єднання. Спробуйте ще раз";
  static const _photoSoonMessage = 'Завантаження фото скоро буде доступно';
  static const _limitReachedMessage = 'Досягнуто ліміт: максимум 10 авто';

  late final VehiclesController _controller;
  final _labelController = TextEditingController();
  final _plateController = TextEditingController();

  bool _isAddFormOpen = false;
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();
    _controller = VehiclesController(
      widget.repository ?? createVehiclesRepository(),
    );
    _loadVehicles();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _plateController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadVehicles({bool isRefresh = false}) async {
    await _controller.loadVehicles();
    if (!mounted) return;

    if (!_controller.hasError) {
      if (!_hasLoadedOnce) {
        setState(() => _hasLoadedOnce = true);
      }
      return;
    }

    if (isRefresh && _hasLoadedOnce) {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showActionError(message);
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: AppColors.homeOnPrimary,
              fontSize: 16,
            ),
          ),
          backgroundColor: AppColors.homePrimary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  void _showActionError(String message) {
    if (!mounted) return;
    showAppMessage(
      context,
      message,
      variant: AppMessageVariant.errorThreePaws,
    );
  }

  void _showPhotoSoon() {
    _showSnackBar(_photoSoonMessage);
  }

  void _toggleAddForm() {
    if (_controller.isLoading && !_hasLoadedOnce) return;

    if (_isAddFormOpen) {
      FocusScope.of(context).unfocus();
      setState(() => _isAddFormOpen = false);
      return;
    }

    if (_controller.vehicles.length >= _maxVehicles) {
      _showSnackBar(_limitReachedMessage);
      return;
    }

    setState(() => _isAddFormOpen = true);
  }

  Future<void> _submitAddVehicle() async {
    if (_controller.isSubmitting) return;

    if (_controller.vehicles.length >= _maxVehicles) {
      setState(() => _isAddFormOpen = false);
      _showSnackBar(_limitReachedMessage);
      return;
    }

    final plate = _plateController.text.trim();
    if (plate.isEmpty) {
      _showSnackBar('Введіть номерний знак');
      return;
    }

    final label = _labelController.text.trim();
    FocusScope.of(context).unfocus();

    final created = await _controller.addVehicle(
      plate,
      label.isEmpty ? null : label,
    );
    if (!mounted) return;

    if (created != null) {
      _labelController.clear();
      _plateController.clear();
      setState(() {
        _hasLoadedOnce = true;
        _isAddFormOpen = false;
      });
    } else {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showActionError(message);
    }
  }

  Future<void> _deleteVehicle(Vehicle vehicle) async {
    if (_controller.isSubmitting) return;

    final deleted = await _controller.deleteVehicle(vehicle.id);
    if (!mounted) return;

    if (!deleted) {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showActionError(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final isInitialLoading =
                _controller.isLoading &&
                !_hasLoadedOnce &&
                _controller.vehicles.isEmpty;
            final isInitialError =
                !_controller.isLoading &&
                _controller.hasError &&
                !_hasLoadedOnce &&
                _controller.vehicles.isEmpty;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MyCarsHeader(
                  isAddFormOpen: _isAddFormOpen,
                  isAddDisabled: isInitialLoading,
                  onBack: () => Navigator.of(context).maybePop(),
                  onAddTap: _toggleAddForm,
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.homePrimary,
                    backgroundColor: AppColors.homeCard,
                    onRefresh: () => _loadVehicles(isRefresh: true),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.homeScreenPadding,
                        AppDimens.spaceS,
                        AppDimens.homeScreenPadding,
                        AppDimens.spaceL,
                      ),
                      children: _buildBodyItems(
                        context,
                        isInitialLoading: isInitialLoading,
                        isInitialError: isInitialError,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildBodyItems(
    BuildContext context, {
    required bool isInitialLoading,
    required bool isInitialError,
  }) {
    if (isInitialLoading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 64),
          child: Center(child: LoadingDots()),
        ),
      ];
    }

    if (isInitialError && !_isAddFormOpen) {
      return [
        _VehiclesErrorCard(
          message: _controller.errorMessage ?? _fallbackError,
          onRetry: () => _loadVehicles(),
        ),
        const SizedBox(height: AppDimens.spaceM),
        _FineLookupPillButton(
          onTap: () => showFineLookupSheet(context),
        ),
      ];
    }

    final vehicles = _controller.vehicles;
    final children = <Widget>[];

    if (vehicles.isEmpty && !_isAddFormOpen) {
      children.add(const _VehiclesEmptyCard());
      children.add(const SizedBox(height: AppDimens.spaceM));
    } else {
      for (final vehicle in vehicles) {
        children.add(
          VehicleCard(
            key: ValueKey(vehicle.id),
            vehicle: vehicle,
            isBusy: _controller.isSubmitting,
            onDelete: () => _deleteVehicle(vehicle),
            onPhotoTap: _showPhotoSoon,
            finesPanelBuilder:
                widget.finesPanelBuilder ??
                (v) => VehicleFinesPanel(vehicle: v),
            parkingPanelBuilder:
                widget.parkingPanelBuilder ??
                (v) => VehicleParkingPanel(vehicle: v),
          ),
        );
        children.add(const SizedBox(height: AppDimens.spaceM));
      }
    }

    if (_isAddFormOpen) {
      children.add(
        AddVehicleForm(
          labelController: _labelController,
          plateController: _plateController,
          isSubmitting: _controller.isSubmitting,
          onPhotoTap: _showPhotoSoon,
          onSubmit: _submitAddVehicle,
        ),
      );
      children.add(const SizedBox(height: AppDimens.spaceM));
    }

    children.add(
      _FineLookupPillButton(
        onTap: () => showFineLookupSheet(context),
      ),
    );

    return children;
  }
}

class _MyCarsHeader extends StatelessWidget {
  final bool isAddFormOpen;
  final bool isAddDisabled;
  final VoidCallback onBack;
  final VoidCallback onAddTap;

  const _MyCarsHeader({
    required this.isAddFormOpen,
    required this.isAddDisabled,
    required this.onBack,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.smallGap,
        AppDimens.formFieldGap,
        AppDimens.homeScreenPadding,
        AppDimens.formFieldGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: 'Назад',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.homePrimary,
              size: 26,
            ),
          ),
          const SizedBox(height: AppDimens.formFieldGap),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'мої машини',
                    style: AppTextStyles.mapSheetTitle,
                  ),
                ),
                const SizedBox(width: AppDimens.spaceS),
                Tooltip(
                  message: isAddFormOpen ? 'Закрити форму' : 'Додати авто',
                  child: Material(
                    color: isAddFormOpen
                        ? AppColors.homePrimary
                        : Colors.transparent,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: isAddDisabled
                            ? AppColors.mapApplyDisabled
                            : AppColors.homePrimary,
                        width: 1.8,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: isAddDisabled ? null : onAddTap,
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: Icon(
                          Icons.add,
                          size: 24,
                          color: isAddFormOpen
                              ? AppColors.homeOnPrimary
                              : (isAddDisabled
                                    ? AppColors.mapApplyDisabled
                                    : AppColors.homePrimary),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehiclesEmptyCard extends StatelessWidget {
  const _VehiclesEmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(_MyCarsPageState._cardRadius),
      ),
      child: const Text(
        'немає інформації про ваші машини\nдодайте скориставшись кнопкою вище',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.homePrimary,
          fontSize: 18,
          height: 1.3,
        ),
      ),
    );
  }
}

class _VehiclesErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _VehiclesErrorCard({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final retryTheme = Theme.of(context).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 4,
          shadowColor: AppColors.homeShadow,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 18,
          ),
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(_MyCarsPageState._cardRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.homePrimary,
              fontSize: 18,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppDimens.spaceM),
          SizedBox(
            width: 220,
            height: AppDimens.buttonHeight,
            child: Theme(
              data: retryTheme,
              child: RedButton(
                text: 'Спробувати ще раз',
                onPressed: onRetry,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FineLookupPillButton extends StatelessWidget {
  final VoidCallback onTap;

  const _FineLookupPillButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: AppColors.homeCard,
        shape: StadiumBorder(
          side: BorderSide(
            color: AppColors.homePrimary.withValues(alpha: 0.45),
            width: 1.4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: AppColors.homePrimary,
                ),
                SizedBox(width: 8),
                Text(
                  'пошук штрафу за номером',
                  style: TextStyle(
                    color: AppColors.homePrimary,
                    fontSize: 17,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
