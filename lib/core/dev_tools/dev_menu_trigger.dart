import 'package:material_ui/material_ui.dart';

import 'dev_menu_sheet.dart';

/// Invisible dev-only gesture trigger placed in `MaterialApp.builder`.
/// Opens the hidden Dev Tools menu on 5 rapid taps in the top-right corner
/// or a long press in the same corner.
class DevMenuTrigger extends StatefulWidget {
  const DevMenuTrigger({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<DevMenuTrigger> createState() => _DevMenuTriggerState();
}

class _DevMenuTriggerState extends State<DevMenuTrigger> {
  static const int _requiredTaps = 5;
  static const Duration _tapWindow = Duration(seconds: 2);

  int _tapCount = 0;
  DateTime? _lastTapTime;
  bool _isMenuOpen = false;

  void _handleTap() {
    final now = DateTime.now();
    if (_lastTapTime == null || now.difference(_lastTapTime!) > _tapWindow) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }
    _lastTapTime = now;

    if (_tapCount >= _requiredTaps) {
      _tapCount = 0;
      _openMenu();
    }
  }

  Future<void> _openMenu() async {
    if (_isMenuOpen) return;
    final context = widget.navigatorKey.currentContext;
    if (context == null) return;

    _isMenuOpen = true;
    try {
      await showDevMenu(context);
    } finally {
      _isMenuOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _handleTap,
              onLongPress: _openMenu,
              child: const SizedBox(width: 56, height: 56),
            ),
          ),
        ),
      ],
    );
  }
}
