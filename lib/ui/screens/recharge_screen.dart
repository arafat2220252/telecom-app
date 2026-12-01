import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({
    super.key,
    required this.userPhoneNumber,
    required this.currentBalanceBdt,
    this.initialAmount = 100.0,
    this.initialMethod = 'bKash',
    required this.onRecharge,
    required this.onBack,
  });

  final String userPhoneNumber;
  final double currentBalanceBdt;
  final double initialAmount;
  final String initialMethod;
  final ActionResult Function(double amountBdt, String target, String method)
      onRecharge;
  final VoidCallback onBack;

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  static const _quickAmounts = [20, 50, 100, 199, 500, 1000];
  static const _paymentMethods = [
    'bKash',
    'Nagad',
    'Rocket',
    'Visa / Mastercard',
    'GPAY',
  ];

  late final TextEditingController _phoneController;
  late final TextEditingController _amountController;
  late String _selectedMethod;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.userPhoneNumber);
    _amountController =
        TextEditingController(text: widget.initialAmount.toInt().toString());
    _selectedMethod = _paymentMethods.contains(widget.initialMethod)
        ? widget.initialMethod
        : 'bKash';
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _showResultDialog(ActionResult result) {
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
          result.isSuccess ? 'Recharge Successful' : 'Recharge Error',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Top Up Balance',
            subtitle: 'Instant prepaid mobile recharge',
            onBack: widget.onBack,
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
                      Text(
                        'Recipient & Amount',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        decoration: InputDecoration(
                          labelText: 'GP Number (017 / 013)',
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
                  'Payment Wallet & Cards',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ..._paymentMethods.map((method) {
                  final isSelected = _selectedMethod == method;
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
                          Row(
                            children: [
                              PaymentWalletLogo(method: method, size: 38),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    method == 'Visa / Mastercard'
                                        ? 'Debit & Credit Cards'
                                        : 'Instant digital wallet',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
                    onPressed: () {
                      final amount =
                          double.tryParse(_amountController.text) ?? 0.0;
                      final result = widget.onRecharge(
                        amount,
                        _phoneController.text,
                        _selectedMethod,
                      );
                      _showResultDialog(result);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gpOrangeAccent,
                      foregroundColor: Colors.white,
                      shape: ContinuousRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      'Confirm Recharge via $_selectedMethod',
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
