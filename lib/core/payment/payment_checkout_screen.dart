import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'payment_flow_result.dart';

class PaymentCheckoutScreen extends StatefulWidget {
  final String checkoutUrl;
  final String title;

  const PaymentCheckoutScreen({
    super.key,
    required this.checkoutUrl,
    this.title = 'Оплата',
  });

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  late final WebViewController _controller;
  late final Uri? _initialUri;
  late final String? _initialHost;

  int _progress = 0;
  bool _isLoading = true;
  bool _hasLoadError = false;
  bool _hasPopped = false;

  @override
  void initState() {
    super.initState();

    final parsed = Uri.tryParse(widget.checkoutUrl.trim());
    final hasValidHttpScheme =
        parsed != null &&
        (parsed.scheme == 'http' || parsed.scheme == 'https') &&
        parsed.host.isNotEmpty;

    _initialUri = hasValidHttpScheme ? parsed : null;
    _initialHost = _initialUri?.host.toLowerCase();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.homeCard)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() {
              _progress = progress;
              _isLoading = progress < 100;
            });
          },
          onPageStarted: (url) {
            final uri = Uri.tryParse(url);
            if (uri != null && _isReturnRedirect(uri)) {
              _finish(PaymentFlowResult.returned);
              return;
            }
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _hasLoadError = false;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              _progress = 100;
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            if (!(error.isForMainFrame ?? true)) return;
            if (!mounted || _hasPopped) return;
            setState(() {
              _isLoading = false;
              _hasLoadError = true;
            });
          },
          onNavigationRequest: (request) {
            if (!request.isMainFrame) {
              return NavigationDecision.navigate;
            }
            final uri = Uri.tryParse(request.url);
            if (uri != null && _isReturnRedirect(uri)) {
              _finish(PaymentFlowResult.returned);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    if (_initialUri != null) {
      _controller.loadRequest(_initialUri);
    } else {
      _isLoading = false;
      _hasLoadError = true;
    }
  }

  static bool _isMonobankHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'pay.mbnk.biz' ||
        normalized.endsWith('.mbnk.biz') ||
        normalized == 'api.monobank.ua' ||
        normalized.endsWith('.monobank.ua');
  }

  static bool _isInternalScheme(String scheme) {
    return scheme == 'about' ||
        scheme == 'data' ||
        scheme == 'blob' ||
        scheme == 'javascript';
  }

  bool _isReturnRedirect(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    if (_isInternalScheme(scheme)) return false;

    if (scheme != 'http' && scheme != 'https') {
      return true;
    }

    final host = uri.host.toLowerCase();
    if (host.isEmpty) return false;

    if (_isMonobankHost(host)) return false;

    if (_initialHost != null &&
        !_isMonobankHost(_initialHost) &&
        host == _initialHost) {
      return false;
    }

    return true;
  }

  void _finish(PaymentFlowResult result) {
    if (_hasPopped || !mounted) return;
    _hasPopped = true;
    Navigator.of(context).pop(result);
  }

  void _retry() {
    if (_initialUri == null) return;
    setState(() {
      _hasLoadError = false;
      _isLoading = true;
      _progress = 0;
    });
    _controller.loadRequest(_initialUri);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _finish(PaymentFlowResult.cancelled);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.homeCard,
        appBar: AppBar(
          backgroundColor: AppColors.homeBackground,
          foregroundColor: AppColors.homePrimary,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Закрити',
            onPressed: () => _finish(PaymentFlowResult.cancelled),
          ),
          title: Text(
            widget.title,
            style: const TextStyle(
              color: AppColors.homePrimary,
              fontSize: 22,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => _finish(PaymentFlowResult.returned),
              child: const Text(
                'Готово',
                style: TextStyle(
                  color: AppColors.homePrimary,
                  fontSize: 18,
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: _isLoading
                ? LinearProgressIndicator(
                    value: _progress > 0 && _progress < 100
                        ? _progress / 100.0
                        : null,
                    minHeight: 3,
                    color: AppColors.homePrimary,
                    backgroundColor: AppColors.fieldSolid,
                  )
                : const SizedBox(height: 3),
          ),
        ),
        body: _hasLoadError
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.spaceL),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Не вдалося відкрити сторінку оплати. Перевірте з'єднання та спробуйте ще раз.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.homeBodyText,
                          fontSize: 18,
                        ),
                      ),
                      if (_initialUri != null) ...[
                        const SizedBox(height: AppDimens.spaceM),
                        OutlinedButton(
                          onPressed: _retry,
                          child: const Text('Спробувати ще раз'),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            : WebViewWidget(controller: _controller),
      ),
    );
  }
}
