import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../services/app_integrations_config.dart';
import '../../services/bd_telecom_helper.dart';
import '../../services/sslcommerz_service.dart';
import '../../theme/app_theme.dart';
import '../components/integrations_settings_sheet.dart';
import '../components/wallet_components.dart';
import 'sslcommerz_checkout_screen.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({
    super.key,
    required this.userPhoneNumber,
    required this.currentBalanceBdt,
    this.userName = 'MYGP Subscriber',
    this.userEmail = '',
    this.initialAmount = 100.0,
    this.initialMethod = 'bKash',
    this.sslCommerzService,
    required this.onRecharge,
    required this.onBack,
  });

  final String userPhoneNumber;
  final double currentBalanceBdt;
  final String userName;
  final String userEmail;
  final double initialAmount;
  final String initialMethod;
  final SslCommerzService? sslCommerzService;
  final ActionResult Function(double amountBdt, String target, String method)
      onRecharge;
  final VoidCallback onBack;

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  static const _quickAmounts = [20, 50, 100, 199, 500, 1000];
  static const String sslCommerzMethod = 'SSLCommerz (Free Sandbox)';
  static const _paymentMethods = [
    sslCommerzMethod,
    'bKash',
    'Nagad',
    'Rocket',
    'Visa / Mastercard',
    'GPAY',
  ];

  late final TextEditingController _phoneController;
  late final TextEditingController _amountController;
  late final SslCommerzService _sslCommerzService;
  late String _selectedMethod;
  bool _isStartingGateway = false;

  @override
  void initState() {
    super.initState();
    _sslCommerzService = widget.sslCommerzService ?? SslCommerzService();
    _phoneController = TextEditingController(text: widget.userPhoneNumber);
    _amountController =
        TextEditingController(text: widget.initialAmount.toInt().toString());
    if (_paymentMethods.contains(widget.initialMethod)) {
      _selectedMethod = widget.initialMethod;
    } else if (widget.initialMethod.toLowerCase().contains('ssl')) {
      _selectedMethod = sslCommerzMethod;
    } else {
      _selectedMethod = 'bKash';
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _showResultDialog(ActionResult result, {String? extraTitle}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          result.isSuccess
              ? CupertinoIcons.checkmark_alt_circle_fill
              : CupertinoIcons.exclamationmark_circle_fill,
          color: result.isSuccess
              ? AppColors.gpGreenAccent
              : AppColors.gpOrangeAccent,
        ),
        title: Text(
          extraTitle ??
              (result.isSuccess ? 'Recharge Successful' : 'Recharge Error'),
        ),
        content: Text(result.message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (result.isSuccess) widget.onBack();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleConfirmRecharge() async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final target = BdTelecomHelper.sanitizeLocalPhone(_phoneController.text);

    if (_selectedMethod != sslCommerzMethod) {
      final result = widget.onRecharge(amount, target, _selectedMethod);
      _showResultDialog(result);
      return;
    }

    if (target.length != 11 || !target.startsWith('01')) {
      _showResultDialog(
        ActionResult.failure(
          'Enter a valid 11-digit BD mobile number starting with 01',
        ),
      );
      return;
    }
    if (amount < 10.0) {
      _showResultDialog(
        ActionResult.failure('Minimum SSLCommerz payment amount is Tk 10'),
      );
      return;
    }

    setState(() => _isStartingGateway = true);
    final session = await _sslCommerzService.initSession(
      amountBdt: amount,
      customerName: widget.userName,
      customerEmail: widget.userEmail,
      customerPhone: target,
      productName: 'MYGP Top Up Tk ${amount.toStringAsFixed(0)} ($target)',
    );
    if (!mounted) return;
    setState(() => _isStartingGateway = false);

    if (!session.isSuccess) {
      _showResultDialog(
        ActionResult.failure(
          session.failedReason.isNotEmpty
              ? session.failedReason
              : 'Could not connect to SSLCommerz Sandbox.',
        ),
        extraTitle: 'SSLCommerz Session Error',
      );
      return;
    }

    final outcome = await Navigator.of(context).push<SslCommerzPaymentOutcome>(
      MaterialPageRoute(
        builder: (_) => SslCommerzCheckoutScreen(
          gatewayUrl: session.gatewayPageUrl,
          tranId: session.tranId,
          amountBdt: amount,
          productName: 'Top Up $target',
          sslCommerzService: _sslCommerzService,
        ),
      ),
    );

    if (!mounted || outcome == null) return;

    if (!outcome.isSuccess) {
      _showResultDialog(
        ActionResult.failure(outcome.message),
        extraTitle: 'Payment Not Completed',
      );
      return;
    }

    final methodLabel = outcome.cardType.isNotEmpty
        ? 'SSLCommerz (${outcome.cardType})'
        : 'SSLCommerz';
    final result = widget.onRecharge(amount, target, methodLabel);
    final fullMessage =
        '${result.message}\nTran ID: ${outcome.tranId}${outcome.valId.isNotEmpty ? "\nVal ID: ${outcome.valId}" : ""}';
    _showResultDialog(
      result.isSuccess
          ? ActionResult.success(fullMessage)
          : ActionResult.failure(fullMessage),
      extraTitle: 'SSLCommerz Payment Verified',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final op = BdTelecomHelper.detectOperator(_phoneController.text);
    final config = AppIntegrationsConfig.instance;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Top Up Balance',
            subtitle: 'Instant recharge & SSLCommerz API',
            onBack: widget.onBack,
            actions: [
              IconButton(
                tooltip: 'Payment Gateway Settings',
                onPressed: () => showIntegrationsSettingsSheet(
                  context,
                  initialSection: SettingsFocusSection.payment,
                ),
                icon: const Icon(CupertinoIcons.slider_horizontal_3, size: 19),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                WalletGradientCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CURRENT BALANCE',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tk ${widget.currentBalanceBdt.toStringAsFixed(2)}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const WalletIconBadge(
                        icon: CupertinoIcons.creditcard,
                        tint: Colors.white,
                        size: 46,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recipient & Amount',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (op != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: op.color.withValues(alpha: 0.14),
                              ),
                              child: Text(
                                op.name,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: op.color,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        decoration: InputDecoration(
                          labelText: 'BD Mobile Number (013 - 019)',
                          prefixIcon:
                              const Icon(CupertinoIcons.device_phone_portrait),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _amountController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(5),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Amount (Min Tk 10)',
                          prefixText: 'Tk ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _quickAmounts.map((amt) {
                            final selected =
                                _amountController.text == amt.toString();
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  'Tk $amt',
                                  style: TextStyle(
                                    color: selected ? scheme.onPrimary : null,
                                  ),
                                ),
                                selected: selected,
                                selectedColor: scheme.primary,
                                onSelected: (_) => setState(
                                  () => _amountController.text = amt.toString(),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Payment Gateway & Wallets',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ..._paymentMethods.map((method) {
                  final isSelected = _selectedMethod == method;
                  final isSsl = method == sslCommerzMethod;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: WalletSurfaceCard(
                      onTap: () => setState(() => _selectedMethod = method),
                      borderColor: isSelected ? scheme.primary : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                PaymentWalletLogo(method: method, size: 38),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              method,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.w500,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (isSsl) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                                color: AppColors.gpGreenAccent
                                                    .withValues(alpha: 0.16),
                                              ),
                                              child: Text(
                                                'LIVE API',
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  color:
                                                      AppColors.gpGreenAccent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        isSsl
                                            ? 'Cards, bKash, Nagad & Banks (Store: ${config.sslCommerzStoreId})'
                                            : (method == 'Visa / Mastercard'
                                                  ? 'Debit & Credit Cards'
                                                  : 'Instant digital wallet'),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              CupertinoIcons.checkmark_alt_circle_fill,
                              color: scheme.primary,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _isStartingGateway ? null : _handleConfirmRecharge,
                    style: FilledButton.styleFrom(
                      backgroundColor: _selectedMethod == sslCommerzMethod
                          ? const Color(0xFF0E6E52)
                          : AppColors.gpOrangeAccent,
                      foregroundColor: Colors.white,
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: _isStartingGateway
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.4,
                            ),
                          )
                        : Text(
                            _selectedMethod == sslCommerzMethod
                                ? 'Pay via SSLCommerz Sandbox'
                                : 'Confirm Recharge via $_selectedMethod',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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
