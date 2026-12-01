import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../controllers/action_result.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class FlexiplanScreen extends StatelessWidget {
  const FlexiplanScreen({
    super.key,
    required this.mainBalanceBdt,
    required this.fnfNumbers,
    required this.onPurchaseFlexiplan,
    required this.onBack,
  });

  final double mainBalanceBdt;
  final List<String> fnfNumbers;
  final ActionResult Function({
    required int dataMb,
    required int minutes,
    required int sms,
    required int validityDays,
    required double priceBdt,
    String? recipientNumber,
  }) onPurchaseFlexiplan;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Flexiplan',
            subtitle: 'Build your custom myGP bundle',
            onBack: onBack,
          ),
          Expanded(
            child: FlexiplanContent(
              mainBalanceBdt: mainBalanceBdt,
              fnfNumbers: fnfNumbers,
              onPurchaseFlexiplan: onPurchaseFlexiplan,
            ),
          ),
        ],
      ),
    );
  }
}

class FlexiplanContent extends StatefulWidget {
  const FlexiplanContent({
    super.key,
    required this.mainBalanceBdt,
    required this.fnfNumbers,
    required this.onPurchaseFlexiplan,
  });

  final double mainBalanceBdt;
  final List<String> fnfNumbers;
  final ActionResult Function({
    required int dataMb,
    required int minutes,
    required int sms,
    required int validityDays,
    required double priceBdt,
    String? recipientNumber,
  }) onPurchaseFlexiplan;

  @override
  State<FlexiplanContent> createState() => _FlexiplanContentState();
}

class _FlexiplanContentState extends State<FlexiplanContent> {
  static const _validityOptions = [1, 3, 7, 15, 30];
  static const _dataOptionsMb = [0, 500, 1024, 3072, 5120, 10240, 25600];
  static const _minuteOptions = [0, 50, 100, 200, 500, 1000];
  static const _smsOptions = [0, 50, 100, 300, 500];

  int _selectedValidity = 7;
  int _selectedDataMb = 3072;
  int _selectedMinutes = 100;
  int _selectedSms = 50;
  bool _sendAsGift = false;
  late final TextEditingController _recipientController;

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController();
  }

  @override
  void dispose() {
    _recipientController.dispose();
    super.dispose();
  }

  double get _baseDataPrice => switch (_selectedDataMb) {
        0 => 0.0,
        500 => 24.0,
        1024 => 42.0,
        3072 => 89.0,
        5120 => 129.0,
        10240 => 199.0,
        _ => 349.0,
      };

  double get _validityFactor => switch (_selectedValidity) {
        1 => 0.75,
        3 => 0.85,
        7 => 1.0,
        15 => 1.15,
        _ => 1.30,
      };

  void _showResultDialog(ActionResult result) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.check_circle_rounded,
          color: result.isSuccess
              ? AppColors.gpGreenAccent
              : AppColors.gpOrangeAccent,
        ),
        title: Text(
          result.isSuccess ? 'Flexiplan Confirmed' : 'Unable to Proceed',
        ),
        content: Text(result.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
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

    final rawPrice = (_baseDataPrice +
            (_selectedMinutes * 0.55) +
            (_selectedSms * 0.12)) *
        _validityFactor;
    final finalPrice = (rawPrice * 0.90).roundToDouble();
    final savings = (rawPrice - finalPrice).round().clamp(0, 99999);
    final earnedPoints = (finalPrice / 5.0).round().clamp(5, 99999);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        WalletGradientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'CUSTOM BUNDLE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.gpGreenAccent,
                    ),
                    child: Text(
                      '10% Savings',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Tk ${finalPrice.toStringAsFixed(0)}',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                'Balance: Tk ${widget.mainBalanceBdt.toStringAsFixed(2)}  |  Save Tk $savings  |  +$earnedPoints GP Points',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        WalletSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _FlexiSelectorSection<int>(
                title: 'Validity',
                icon: Icons.tune_rounded,
                options: _validityOptions,
                selected: _selectedValidity,
                labelFor: (v) => '$v ${v == 1 ? 'Day' : 'Days'}',
                onSelect: (v) => setState(() => _selectedValidity = v),
              ),
              const SizedBox(height: 14),
              _FlexiSelectorSection<int>(
                title: 'Internet Data',
                icon: Icons.language_rounded,
                options: _dataOptionsMb,
                selected: _selectedDataMb,
                labelFor: (mb) => mb == 0
                    ? '0 MB'
                    : (mb >= 1024 ? '${mb ~/ 1024} GB' : '$mb MB'),
                onSelect: (v) => setState(() => _selectedDataMb = v),
              ),
              const SizedBox(height: 14),
              _FlexiSelectorSection<int>(
                title: 'Talktime Minutes',
                icon: Icons.phone_rounded,
                options: _minuteOptions,
                selected: _selectedMinutes,
                labelFor: (v) => '$v Mins',
                onSelect: (v) => setState(() => _selectedMinutes = v),
              ),
              const SizedBox(height: 14),
              _FlexiSelectorSection<int>(
                title: 'SMS Pack',
                icon: Icons.sms_rounded,
                options: _smsOptions,
                selected: _selectedSms,
                labelFor: (v) => '$v SMS',
                onSelect: (v) => setState(() => _selectedSms = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        WalletSurfaceCard(
          borderColor:
              _sendAsGift ? AppColors.gpOrangeAccent : null,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.card_giftcard_rounded,
                    color: AppColors.gpOrangeAccent,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Send Flexiplan as Gift',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Surprise a GP friend with a custom bundle',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _sendAsGift,
                    onChanged: (v) => setState(() => _sendAsGift = v),
                  ),
                ],
              ),
              if (_sendAsGift) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _recipientController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Recipient GP Number (017XXXXXXXX)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                if (widget.fnfNumbers.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: widget.fnfNumbers.map((fnf) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => _recipientController.text = fnf,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: scheme.primaryContainer,
                                ),
                                child: Text(
                                  'F&F: $fnf',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: finalPrice > 0.0
                ? () {
                    final result = widget.onPurchaseFlexiplan(
                      dataMb: _selectedDataMb,
                      minutes: _selectedMinutes,
                      sms: _selectedSms,
                      validityDays: _selectedValidity,
                      priceBdt: finalPrice,
                      recipientNumber:
                          _sendAsGift ? _recipientController.text : null,
                    );
                    _showResultDialog(result);
                  }
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: _sendAsGift
                  ? AppColors.gpOrangeAccent
                  : AppColors.gpCyanPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              _sendAsGift
                  ? 'Send Flexiplan Gift - Tk ${finalPrice.toStringAsFixed(0)}'
                  : 'Buy Flexiplan - Tk ${finalPrice.toStringAsFixed(0)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FlexiSelectorSection<T> extends StatelessWidget {
  const _FlexiSelectorSection({
    required this.title,
    required this.icon,
    required this.options,
    required this.selected,
    required this.labelFor,
    required this.onSelect,
  });

  final String title;
  final IconData icon;
  final List<T> options;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: scheme.primary, size: 18),
            const SizedBox(width: 6),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final isSelected = opt == selected;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    labelFor(opt),
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? scheme.onPrimary : null,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: scheme.primary,
                  onSelected: (_) => onSelect(opt),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
