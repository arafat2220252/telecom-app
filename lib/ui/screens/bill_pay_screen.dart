import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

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
    required this.onPayBill,
    required this.onBack,
  });

  final double mainBalanceBdt;
  final ActionResult Function({
    required String biller,
    required String accountNumber,
    required double amountBdt,
  }) onPayBill;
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
  String? _statusMessage;
  bool _statusIsError = false;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'GPAY Utility Bills',
            subtitle: 'Zero-fee electricity, gas, water & Wi-Fi',
            onBack: widget.onBack,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
