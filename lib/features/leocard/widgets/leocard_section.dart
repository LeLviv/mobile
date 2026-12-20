import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/payment/money_date_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/loading_dots.dart';
import '../../../core/widgets/red_button.dart';
import '../controller/leocard_controller.dart';
import '../data/leocard_repository.dart';
import '../data/leocard_repository_factory.dart';
import '../leocard_topup_page.dart';
import '../models/leocard.dart';
import 'add_leocard_form.dart';
import 'leocard_artwork_card.dart';

/// Self-contained LeoCard widget for the Transport («рух») tab.
class LeocardSection extends StatefulWidget {
  final LeocardRepository? repository;

  const LeocardSection({
    super.key,
    this.repository,
  });

  @override
  State<LeocardSection> createState() => _LeocardSectionState();
}

class _LeocardSectionState extends State<LeocardSection> {
  static const int _maxCards = 5;
  static const _fallbackError = "Помилка з'єднання. Спробуйте ще раз";
  static const _limitReachedMessage = 'Досягнуто ліміт: максимум 5 карток';
  static const _invalidCardNumberMessage =
      'Номер картки має містити 8–19 цифр';

  late final LeocardController _controller;
  final _cardNumberController = TextEditingController();
  final _pageController = PageController();

  bool _isAddFormOpen = false;
  bool _hasLoadedOnce = false;
  int _selectedIndex = 0;
  String? _selectedCardId;

  @override
  void initState() {
    super.initState();
    _controller = LeocardController(
      widget.repository ?? createLeocardRepository(),
    );
    _loadCards();
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _pageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _reconcileSelection(List<Leocard> cards) {
    if (cards.isEmpty) {
      _selectedIndex = 0;
      _selectedCardId = null;
      return;
    }

    if (_selectedCardId != null) {
      final matchedIdx = cards.indexWhere((c) => c.id == _selectedCardId);
      if (matchedIdx >= 0) {
        _selectedIndex = matchedIdx;
        _syncPageController(matchedIdx);
        return;
      }
    }

    _selectedIndex = _selectedIndex.clamp(0, cards.length - 1);
    _selectedCardId = cards[_selectedIndex].id;
    _syncPageController(_selectedIndex);
  }

  void _syncPageController(int targetIndex) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      final currentPage = _pageController.page?.round();
      if (currentPage != targetIndex) {
        _pageController.jumpToPage(targetIndex);
      }
    });
  }

  Future<void> _loadCards({
    bool isRefresh = false,
    bool silentError = false,
  }) async {
    await _controller.loadCards();
    if (!mounted) return;

    if (!_controller.hasError) {
      setState(() {
        _hasLoadedOnce = true;
        _reconcileSelection(_controller.cards);
      });
      return;
    }

    if (silentError) {
      _controller.clearError();
      return;
    }

    if (isRefresh && _hasLoadedOnce) {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showError(message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    showAppMessage(
      context,
      message,
      variant: AppMessageVariant.errorThreePaws,
    );
  }

  void _toggleAddForm() {
    if (_controller.isLoading && !_hasLoadedOnce) return;

    if (_isAddFormOpen) {
      FocusScope.of(context).unfocus();
      setState(() => _isAddFormOpen = false);
      return;
    }

    if (_controller.cards.length >= _maxCards) {
      _showError(_limitReachedMessage);
      return;
    }

    setState(() => _isAddFormOpen = true);
  }

  bool _isValidCardNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    if (!RegExp(r'^[\d\s-]+$').hasMatch(trimmed)) return false;
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\s-]'), '');
    return RegExp(r'^\d{8,19}$').hasMatch(digitsOnly);
  }

  Future<void> _submitAddCard() async {
    if (_controller.isSubmitting) return;

    if (_controller.cards.length >= _maxCards) {
      setState(() => _isAddFormOpen = false);
      _showError(_limitReachedMessage);
      return;
    }

    final rawNumber = _cardNumberController.text.trim();
    if (!_isValidCardNumber(rawNumber)) {
      _showError(_invalidCardNumberMessage);
      return;
    }

    FocusScope.of(context).unfocus();

    final created = await _controller.addCard(rawNumber);
    if (!mounted) return;

    if (created != null) {
      _cardNumberController.clear();
      final cards = _controller.cards;
      final newIdx = cards.indexWhere((c) => c.id == created.id);
      final targetIdx = newIdx >= 0 ? newIdx : cards.length - 1;

      setState(() {
        _hasLoadedOnce = true;
        _isAddFormOpen = false;
        _selectedIndex = targetIdx;
        _selectedCardId = created.id;
      });

      if (cards.length > 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_pageController.hasClients) return;
          _pageController.animateToPage(
            targetIdx,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          );
        });
      }
    } else {
      final message = _controller.errorMessage ?? _fallbackError;
      _controller.clearError();
      _showError(message);
    }
  }

  Future<void> _openTopupPage(Leocard card) async {
    FocusScope.of(context).unfocus();

    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LeocardTopupPage(card: card),
      ),
    );
    if (!mounted) return;

    await _loadCards(
      isRefresh: changed == true,
      silentError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final cards = _controller.cards;
        final isInitialLoading =
            _controller.isLoading && !_hasLoadedOnce && cards.isEmpty;
        final isInitialError =
            !_controller.isLoading &&
            _controller.hasError &&
            !_hasLoadedOnce &&
            cards.isEmpty &&
            !_isAddFormOpen;

        if (isInitialLoading) {
          return const _LeocardLoadingPill();
        }

        if (isInitialError) {
          return _LeocardErrorCard(
            message: _controller.errorMessage ?? _fallbackError,
            onRetry: () => _loadCards(),
          );
        }

        // State 0 & State 1 when user has 0 cards
        if (cards.isEmpty) {
          if (_isAddFormOpen) {
            return AddLeocardForm(
              cardNumberController: _cardNumberController,
              isSubmitting: _controller.isSubmitting,
              onSubmit: _submitAddCard,
            );
          }
          return _LeocardEmptyPill(onAddTap: _toggleAddForm);
        }

        // State 2: User has 1..5 cards
        final safeIndex = _selectedIndex.clamp(0, cards.length - 1);
        final selectedCard = cards[safeIndex];

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cards.length == 1)
              LeocardArtworkCard(
                semanticsLabel: 'Картка ЛеоКарт ${selectedCard.cardNumber}',
                onTap: () => _openTopupPage(selectedCard),
                onAddTap: _toggleAddForm,
              )
            else ...[
              AspectRatio(
                aspectRatio: LeocardArtworkCard.aspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: cards.length,
                      onPageChanged: (index) {
                        setState(() {
                          _selectedIndex = index;
                          _selectedCardId = cards[index].id;
                        });
                      },
                      itemBuilder: (context, index) {
                        final item = cards[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: LeocardArtworkCard(
                            key: ValueKey(item.id),
                            semanticsLabel:
                                'Картка ЛеоКарт ${item.cardNumber} (${index + 1} з ${cards.length})',
                            showAddButton: false,
                            onTap: () => _openTopupPage(item),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      top: 12,
                      right: 13,
                      child: LeocardAddCircleButton(
                        isOpen: _isAddFormOpen,
                        onTap: _toggleAddForm,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _LeocardPageIndicators(
                count: cards.length,
                activeIndex: safeIndex,
              ),
            ],
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _isAddFormOpen
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: AddLeocardForm(
                        cardNumberController: _cardNumberController,
                        isSubmitting: _controller.isSubmitting,
                        onSubmit: _submitAddCard,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),
            _LeocardBalanceActionRow(
              balanceText: formatKopiyok(selectedCard.balanceKopiyok),
              isRefreshing: _controller.isLoading,
              onTopupTap: () => _openTopupPage(selectedCard),
              onRefreshTap: () => _loadCards(isRefresh: true),
            ),
          ],
        );
      },
    );
  }
}

class _LeocardLoadingPill extends StatelessWidget {
  const _LeocardLoadingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(28),
      ),
      alignment: Alignment.center,
      child: const LoadingDots(size: 10),
    );
  }
}

class _LeocardEmptyPill extends StatelessWidget {
  final VoidCallback onAddTap;

  const _LeocardEmptyPill({required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.homeCard,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAddTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'інформації про картки немає, додайте картку',
                  style: TextStyle(
                    color: AppColors.homePrimary,
                    fontSize: 15.5,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.homePrimary,
                    width: 1.6,
                  ),
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.homePrimary,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeocardErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LeocardErrorCard({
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
          elevation: 2,
          shadowColor: AppColors.homeShadow,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 17,
          ),
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.homePrimary,
              fontSize: 16.5,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: AppDimens.buttonHeightCompact,
            child: Theme(
              data: retryTheme,
              child: RedButton(
                text: 'Спробувати ще раз',
                compact: true,
                onPressed: onRetry,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeocardPageIndicators extends StatelessWidget {
  final int count;
  final int activeIndex;

  const _LeocardPageIndicators({
    required this.count,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 14 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.homePrimary
                : AppColors.homePrimary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

class _LeocardBalanceActionRow extends StatelessWidget {
  final String balanceText;
  final bool isRefreshing;
  final VoidCallback onTopupTap;
  final VoidCallback onRefreshTap;

  const _LeocardBalanceActionRow({
    required this.balanceText,
    required this.isRefreshing,
    required this.onTopupTap,
    required this.onRefreshTap,
  });

  static const _rowHeight = 50.0;
  static const _pillRadius = 20.0;
  static const _squareRadius = 15.0;

  static const _softShadow = [
    BoxShadow(
      color: AppColors.mapShadowLight,
      blurRadius: 8,
      offset: Offset(0, 3),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Container(
            height: _rowHeight,
            constraints: const BoxConstraints(minWidth: 146),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(_pillRadius),
              boxShadow: _softShadow,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(_pillRadius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTopupTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        balanceText,
                        maxLines: 1,
                        style: const TextStyle(
                          color: AppColors.homePrimary,
                          fontSize: 30,
                          height: 1.05,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _ActionSquareButton(
          size: _rowHeight,
          radius: _squareRadius,
          tooltip: 'Поповнити ЛеоКарт',
          onTap: onTopupTap,
          child: const CustomPaint(
            size: Size(30, 30),
            painter: _CircleDollarIconPainter(color: AppColors.homePrimary),
          ),
        ),
        const SizedBox(width: 10),
        _ActionSquareButton(
          size: _rowHeight,
          radius: _squareRadius,
          tooltip: 'Оновити баланс',
          onTap: isRefreshing ? null : onRefreshTap,
          child: isRefreshing
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.homePrimary,
                  ),
                )
              : const CustomPaint(
                  size: Size(30, 30),
                  painter: _RefreshCheckIconPainter(
                    color: AppColors.homePrimary,
                  ),
                ),
        ),
      ],
    );
  }
}

class _ActionSquareButton extends StatelessWidget {
  final double size;
  final double radius;
  final String tooltip;
  final VoidCallback? onTap;
  final Widget child;

  const _ActionSquareButton({
    required this.size,
    required this.radius,
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: _LeocardBalanceActionRow._softShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// Crisp circle + `$` vector icon matching the Figma `($)` top-up square button.
class _CircleDollarIconPainter extends CustomPainter {
  final Color color;

  const _CircleDollarIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.44;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(Offset(cx, cy), r, paint);

    // Vertical stem ticks at top and bottom of '$'
    canvas.drawLine(
      Offset(cx, cy - r * 0.56),
      Offset(cx, cy + r * 0.56),
      paint..strokeWidth = 1.8,
    );

    // S-curve of '$'
    final w = r * 0.34;
    final h = r * 0.38;
    final sPath = Path()
      ..moveTo(cx + w * 0.9, cy - h * 0.65)
      ..cubicTo(
        cx + w * 0.7,
        cy - h * 1.15,
        cx - w * 1.1,
        cy - h * 1.1,
        cx - w * 0.95,
        cy - h * 0.45,
      )
      ..cubicTo(
        cx - w * 0.85,
        cy - h * 0.02,
        cx + w * 1.05,
        cy + h * 0.02,
        cx + w * 0.95,
        cy + h * 0.50,
      )
      ..cubicTo(
        cx + w * 0.85,
        cy + h * 1.12,
        cx - w * 0.8,
        cy + h * 1.12,
        cx - w * 0.95,
        cy + h * 0.62,
      );
    canvas.drawPath(sPath, paint..strokeWidth = 1.9);
  }

  @override
  bool shouldRepaint(covariant _CircleDollarIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Crisp clockwise circular refresh arrow with centered checkmark matching Figma.
class _RefreshCheckIconPainter extends CustomPainter {
  final Color color;

  const _RefreshCheckIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.43;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Clockwise circular arc starting near bottom-right (~50 deg) going ~315 deg
    // around to right (~5 deg) where the downward arrowhead sits.
    const startAngle = 0.82; // ~47 deg (bottom-right)
    const sweepAngle = 5.52; // ~316 deg clockwise to ~3 deg (right middle)
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    // Arrowhead at the end of the arc (pointing down-right at right side)
    final endAngle = startAngle + sweepAngle;
    final tip = Offset(
      cx + r * math.cos(endAngle),
      cy + r * math.sin(endAngle),
    );
    final wingLen = size.width * 0.13;
    final arrowPath = Path()
      ..moveTo(tip.dx - wingLen * 0.85, tip.dy - wingLen * 0.65)
      ..lineTo(tip.dx, tip.dy + 0.5)
      ..lineTo(tip.dx + wingLen * 0.72, tip.dy - wingLen * 0.78);
    canvas.drawPath(arrowPath, paint);

    // Centered checkmark inside the circular arrow
    final checkPath = Path()
      ..moveTo(cx - r * 0.36, cy + r * 0.04)
      ..lineTo(cx - r * 0.08, cy + r * 0.32)
      ..lineTo(cx + r * 0.40, cy - r * 0.24);
    canvas.drawPath(checkPath, paint..strokeWidth = 2.1);
  }

  @override
  bool shouldRepaint(covariant _RefreshCheckIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Full-width red pill button `"мої авто"` shown above [LeocardSection] on the Transport tab.
class TransportMyCarsButton extends StatelessWidget {
  final VoidCallback onPressed;

  const TransportMyCarsButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final buttonTheme = Theme.of(context).copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 3,
          shadowColor: AppColors.mapShadow,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
          textStyle: const TextStyle(
            fontFamily: 'Neucha',
            fontSize: 19,
          ),
        ),
      ),
    );

    return SizedBox(
      height: 42,
      child: Theme(
        data: buttonTheme,
        child: RedButton(
          text: 'мої авто',
          onPressed: onPressed,
        ),
      ),
    );
  }
}
