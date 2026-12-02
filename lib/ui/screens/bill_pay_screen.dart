import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../services/sslcommerz_service.dart';
import '../../theme/app_theme.dart';
import '../components/integrations_settings_sheet.dart';
import '../components/wallet_components.dart';
import 'sslcommerz_checkout_screen.dart';

class _UtilityBiller {
  const _UtilityBiller({
    required this.name,
    required this.category,
    required this.icon,
    required this.tint,
  });

  final String name;
  final String category;
  final IconData icon;
  final Color tint;
}

class BillPayScreen extends StatefulWidget {
  const BillPayScreen({
    super.key,
    required this.mainBalanceBdt,
    this.userPhoneNumber = '01700000000',
    this.userName = 'MYGP Subscriber',
    this.userEmail = '',
    required this.onPayBill,
    this.onSslCommerzBillSettled,
    required this.onBack,
  });

  final double mainBalanceBdt;
  final String userPhoneNumber;
  final String userName;
  final String userEmail;
  final ActionResult Function({
    required String biller,
    required String accountNumber,
    required double amountBdt,
  }) onPayBill;
  final ActionResult Function(double amountBdt, String target, String method)?
      onSslCommerzBillSettled;
  final VoidCallback onBack;

  @override
  State<BillPayScreen> createState() => _BillPayScreenState();
}

class _BillPayScreenState extends State<BillPayScreen> {
  static const _billers = [
    _UtilityBiller(
      name: 'DESCO Prepaid',
      category: 'Electricity',
      icon: CupertinoIcons.bolt_fill,
      tint: AppColors.walletGoldAccent,
    ),
    _UtilityBiller(
      name: 'Titas Gas',
      category: 'Gas',
      icon: CupertinoIcons.flame_fill,
      tint: AppColors.gpOrangeAccent,
    ),
    _UtilityBiller(
      name: 'Dhaka WASA',
      category: 'Water',
      icon: CupertinoIcons.drop_fill,
      tint: AppColors.gpCyanPrimary,
    ),
    _UtilityBiller(
      name: 'AmberIT Fiber',
      category: 'Broadband',
      icon: CupertinoIcons.wifi,
      tint: AppColors.walletPurpleAccent,
    ),
  ];

  String _selectedBiller = 'DESCO Prepaid';
  late final TextEditingController _accountController;
  late final TextEditingController _amountController;
  final SslCommerzService _sslCommerzService = SslCommerzService();
  String? _statusMessage;
  bool _statusIsError = false;
  bool _isLaunchingSsl = false;

  @override
  void initState() {
    super.initState();
    _accountController = TextEditingController(text: '44901283');
    _amountController = TextEditingController(text: '120');
  }

  @override
  void dispose() {
    _accountController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _payViaSslCommerz() async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final acct = _accountController.text.trim();
    if (acct.length < 5) {
      setState(() {
        _statusMessage = 'Enter a valid meter/account ID (at least 5 characters)';
        _statusIsError = true;
      });
      return;
    }
    if (amount < 50.0) {
      setState(() {
        _statusMessage = 'Minimum utility bill payment is Tk 50';
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _isLaunchingSsl = true;
      _statusMessage = null;
    });

    final session = await _sslCommerzService.initSession(
      amountBdt: amount,
      customerName: widget.userName,
      customerEmail: widget.userEmail,
      customerPhone: widget.userPhoneNumber,
      productName: 'Bill Pay: $_selectedBiller ($acct)',
      productCategory: 'Utility Bill',
    );
    if (!mounted) return;
    setState(() => _isLaunchingSsl = false);

    if (!session.isSuccess) {
      setState(() {
        _statusMessage = session.failedReason;
        _statusIsError = true;
      });
      return;
    }

    final outcome = await Navigator.of(context).push<SslCommerzPaymentOutcome>(
      MaterialPageRoute(
        builder: (_) => SslCommerzCheckoutScreen(
          gatewayUrl: session.gatewayPageUrl,
          tranId: session.tranId,
          amountBdt: amount,
          productName: '$_selectedBiller ($acct)',
          sslCommerzService: _sslCommerzService,
        ),
      ),
    );
    if (!mounted || outcome == null) return;

    if (!outcome.isSuccess) {
      setState(() {
        _statusMessage = outcome.message;
        _statusIsError = true;
      });
      return;
    }

    // Credit via SSLCommerz then settle the bill so main balance stays balanced
    widget.onSslCommerzBillSettled?.call(
      amount,
      widget.userPhoneNumber,
      'SSLCommerz (${outcome.cardType})',
    );
    final billRes = widget.onPayBill(
      biller: _selectedBiller,
      accountNumber: acct,
      amountBdt: amount,
    );
    setState(() {
      _statusMessage =
          '${billRes.message} | SSLCommerz Tran ID: ${outcome.tranId}';
      _statusIsError = billRes.isFailure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'GPAY Utility Bills',
            subtitle: 'Zero-fee bills & SSLCommerz API',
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
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                WalletGradientCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AVAILABLE GPAY BALANCE',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tk ${widget.mainBalanceBdt.toStringAsFixed(2)}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Instant confirmation  |  0% Service Fee',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                        ],
                      ),
                      const PaymentWalletLogo(method: 'GPAY', size: 46),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Select Biller',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _billers.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 82,
                  ),
                  itemBuilder: (context, index) {
                    final biller = _billers[index];
                    final selected = biller.name == _selectedBiller;
                    return WalletSurfaceCard(
                      onTap: () => setState(() => _selectedBiller = biller.name),
                      borderColor: selected ? biller.tint : null,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          WalletIconBadge(
                            icon: biller.icon,
                            tint: biller.tint,
                            size: 38,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  biller.name,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  biller.category,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _accountController,
                        decoration: InputDecoration(
                          labelText: 'Meter / Consumer ID',
                          prefixIcon: const Icon(CupertinoIcons.doc_text),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Bill Amount (Min Tk 50)',
                          prefixText: 'Tk ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: ShapeDecoration(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      color: _statusIsError
                          ? AppColors.gpOrangeAccent.withValues(alpha: 0.14)
                          : AppColors.gpGreenAccent.withValues(alpha: 0.14),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _statusIsError
                            ? AppColors.gpOrangeAccent
                            : AppColors.gpGreenAccent,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () {
                      final amount =
                          double.tryParse(_amountController.text) ?? 0.0;
                      final res = widget.onPayBill(
                        biller: _selectedBiller,
                        accountNumber: _accountController.text,
                        amountBdt: amount,
                      );
                      setState(() {
                        _statusMessage = res.message;
                        _statusIsError = res.isFailure;
                      });
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      'Pay $_selectedBiller Bill',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _isLaunchingSsl ? null : _payViaSslCommerz,
                    icon: const PaymentWalletLogo(
                      method: 'SSLCommerz',
                      size: 24,
                    ),
                    label: Text(
                      _isLaunchingSsl
                          ? 'Connecting to SSLCommerz...'
                          : 'Pay via SSLCommerz Free Sandbox',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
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
