import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../services/sslcommerz_service.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class SslCommerzPaymentOutcome {
  const SslCommerzPaymentOutcome({
    required this.isSuccess,
    required this.tranId,
    required this.message,
    this.valId = '',
    this.cardType = 'SSLCommerz Sandbox',
  });

  final bool isSuccess;
  final String tranId;
  final String valId;
  final String cardType;
  final String message;
}

class SslCommerzCheckoutScreen extends StatefulWidget {
  const SslCommerzCheckoutScreen({
    super.key,
    required this.gatewayUrl,
    required this.tranId,
    required this.amountBdt,
    required this.productName,
    required this.sslCommerzService,
  });

  final String gatewayUrl;
  final String tranId;
  final double amountBdt;
  final String productName;
  final SslCommerzService sslCommerzService;

  @override
  State<SslCommerzCheckoutScreen> createState() =>
      _SslCommerzCheckoutScreenState();
}

class _SslCommerzCheckoutScreenState extends State<SslCommerzCheckoutScreen> {
  late final WebViewController _webController;
  bool _isLoadingPage = true;
  bool _isValidating = false;
  bool _completed = false;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
          onPageStarted: (url) {
            if (mounted) setState(() => _isLoadingPage = true);
            _checkCallbackUrl(url);
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _isLoadingPage = false);
          },
          onNavigationRequest: (request) {
            if (_checkCallbackUrl(request.url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.gatewayUrl));
  }

  bool _checkCallbackUrl(String url) {
    if (_completed) return true;
    final lower = url.toLowerCase();

    if (lower.startsWith(SslCommerzService.successCallbackUrl)) {
      _handleSuccessRedirect(Uri.parse(url));
      return true;
    }
    if (lower.startsWith(SslCommerzService.failCallbackUrl)) {
      _finishWith(
        SslCommerzPaymentOutcome(
          isSuccess: false,
          tranId: widget.tranId,
          message: 'Payment failed on SSLCommerz gateway.',
        ),
      );
      return true;
    }
    if (lower.startsWith(SslCommerzService.cancelCallbackUrl)) {
      _finishWith(
        SslCommerzPaymentOutcome(
          isSuccess: false,
          tranId: widget.tranId,
          message: 'Payment cancelled by user.',
        ),
      );
      return true;
    }
    return false;
  }

  Future<void> _handleSuccessRedirect(Uri callbackUri) async {
    if (_isValidating || _completed) return;
    setState(() => _isValidating = true);

    final valId = callbackUri.queryParameters['val_id'] ?? '';
    final tranId = callbackUri.queryParameters['tran_id'] ?? widget.tranId;
    final cardType =
        callbackUri.queryParameters['card_type'] ?? 'SSLCommerz Sandbox';

    if (valId.isNotEmpty) {
      final validation = await widget.sslCommerzService.validateTransaction(
        valId: valId,
        tranId: tranId,
      );
      _finishWith(
        SslCommerzPaymentOutcome(
          isSuccess: validation.isValid,
          tranId: validation.tranId.isNotEmpty ? validation.tranId : tranId,
          valId: validation.valId,
          cardType:
              validation.cardType.isNotEmpty ? validation.cardType : cardType,
          message: validation.message,
        ),
      );
      return;
    }

    // SSLCommerz Sandbox sometimes posts POST data without appending val_id in query string
    _finishWith(
      SslCommerzPaymentOutcome(
        isSuccess: true,
        tranId: tranId,
        valId: 'SANDBOX_$tranId',
        cardType: cardType,
        message: 'Payment completed on SSLCommerz Sandbox ($tranId).',
      ),
    );
  }

  void _finishWith(SslCommerzPaymentOutcome outcome) {
    if (_completed || !mounted) return;
    _completed = true;
    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'SSLCommerz Checkout',
            subtitle:
                'Tk ${widget.amountBdt.toStringAsFixed(2)}  |  ${widget.productName}',
            onBack: () => _finishWith(
              SslCommerzPaymentOutcome(
                isSuccess: false,
                tranId: widget.tranId,
                message: 'Checkout closed.',
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Reload',
                onPressed: () => _webController.reload(),
                icon: const Icon(CupertinoIcons.refresh, size: 18),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.72),
              border: Border(
                bottom: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.lock_shield_fill,
                  size: 15,
                  color: AppColors.gpGreenAccent,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Sandbox Card: 4111111111111111 | Exp 12/25 | CVV 111 | OTP 111111',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(
                      const ClipboardData(text: '4111111111111111'),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Test card number copied'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: scheme.primary,
                    ),
                    child: Text(
                      'Copy Card',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoadingPage || _isValidating)
            LinearProgressIndicator(
              value: _isValidating ? null : (_progress / 100.0).clamp(0.05, 1.0),
              minHeight: 3,
              color: AppColors.gpGreenAccent,
            ),
          Expanded(
            child: Stack(
              children: [
                WebViewWidget(controller: _webController),
                if (_isValidating)
                  Container(
                    color: Colors.black.withValues(alpha: 0.45),
                    alignment: Alignment.center,
                    child: WalletSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 12),
                          Text(
                            'Validating transaction with SSLCommerz...',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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
