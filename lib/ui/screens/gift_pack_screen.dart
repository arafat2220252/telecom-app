import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../controllers/action_result.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class GiftPackScreen extends StatefulWidget {
  const GiftPackScreen({
    super.key,
    required this.packs,
    required this.fnfNumbers,
    required this.mainBalanceBdt,
    this.preselectedPackId,
    required this.onSendGift,
    required this.onBack,
  });

  final List<PackItem> packs;
  final List<String> fnfNumbers;
  final double mainBalanceBdt;
  final String? preselectedPackId;
  final ActionResult Function(String packId, String recipient, String note)
      onSendGift;
  final VoidCallback onBack;

  @override
  State<GiftPackScreen> createState() => _GiftPackScreenState();
}

class _GiftPackScreenState extends State<GiftPackScreen> {
  late final TextEditingController _recipientController;
  late final TextEditingController _noteController;
  PackCategory? _selectedCategory;
  late String _selectedPackId;

  static const _quickNotes = [
    'Enjoy this gift pack!',
    'Happy Birthday!',
    'Stay connected!',
    'Thank you!',
  ];

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController();
    _noteController = TextEditingController(text: 'Enjoy this gift pack!');
    _selectedPackId = widget.preselectedPackId ??
        (widget.packs.isNotEmpty ? widget.packs.first.id : '');
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showResultDialog({
    required bool isSuccess,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.check_circle_rounded,
          color:
              isSuccess ? AppColors.gpGreenAccent : AppColors.gpOrangeAccent,
        ),
        title: Text(isSuccess ? 'Gift Sent' : 'Gift Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (isSuccess) widget.onBack();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final filteredPacks = _selectedCategory == null
        ? widget.packs
        : widget.packs
            .where((p) => p.category == _selectedCategory)
            .toList();
    PackItem? selectedPack;
    for (final p in widget.packs) {
      if (p.id == _selectedPackId) {
        selectedPack = p;
        break;
      }
    }
    selectedPack ??= filteredPacks.isNotEmpty ? filteredPacks.first : null;

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Send a Gift',
            subtitle: 'Real-time Firebase gifting & instant alerts',
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                WalletGradientCard(
                  child: Row(
                    children: [
                      const WalletIconBadge(
                        icon: Icons.card_giftcard_rounded,
                        tint: Colors.white,
                        size: 48,
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MYGP GIFT STORE',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                          Text(
                            'Balance: Tk ${widget.mainBalanceBdt.toStringAsFixed(2)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1. Recipient GP Number',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _recipientController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Enter 11-digit number (017XXXXXXXX)',
                          prefixIcon: const Icon(Icons.person_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      if (widget.fnfNumbers.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: widget.fnfNumbers.map((fnf) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () =>
                                      _recipientController.text = fnf,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: scheme.primaryContainer,
                                    ),
                                    child: Text(
                                      fnf,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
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
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '2. Choose Gift Pack',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _GiftCategoryChip(
                        label: 'All',
                        selected: _selectedCategory == null,
                        onSelected: () =>
                            setState(() => _selectedCategory = null),
                      ),
                      const SizedBox(width: 8),
                      _GiftCategoryChip(
                        label: 'Internet',
                        selected: _selectedCategory == PackCategory.internet,
                        onSelected: () => setState(
                          () => _selectedCategory = PackCategory.internet,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _GiftCategoryChip(
                        label: 'Voice',
                        selected: _selectedCategory == PackCategory.minute,
                        onSelected: () => setState(
                          () => _selectedCategory = PackCategory.minute,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _GiftCategoryChip(
                        label: 'Combo',
                        selected: _selectedCategory == PackCategory.bundle,
                        onSelected: () => setState(
                          () => _selectedCategory = PackCategory.bundle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...filteredPacks.map((pack) {
                  final isSelected = pack.id == selectedPack?.id;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: WalletSurfaceCard(
                      onTap: () => setState(() => _selectedPackId = pack.id),
                      borderColor:
                          isSelected ? AppColors.gpOrangeAccent : null,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pack.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${pack.volumeText} | ${pack.validityText} | +${pack.gpPointsEarned} pts',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Tk ${pack.priceBdt.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? AppColors.gpOrangeAccent
                                  : AppColors.gpCyanPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '3. Personal Gift Message',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _noteController,
                        maxLength: 80,
                        decoration: InputDecoration(
                          labelText: 'Write a short note',
                          counterText: '',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _quickNotes.map((preset) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () => _noteController.text = preset,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: scheme.surfaceContainerHighest,
                                  ),
                                  child: Text(
                                    preset,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: () {
                      final pack = selectedPack;
                      if (pack == null) {
                        _showResultDialog(
                          isSuccess: false,
                          message: 'Please select a gift pack',
                        );
                        return;
                      }
                      final res = widget.onSendGift(
                        pack.id,
                        _recipientController.text,
                        _noteController.text,
                      );
                      _showResultDialog(
                        isSuccess: res.isSuccess,
                        message: res.message,
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gpOrangeAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.card_giftcard_rounded, size: 20),
                    label: Text(
                      selectedPack != null
                          ? 'Send Gift - Tk ${selectedPack.priceBdt.toStringAsFixed(0)}'
                          : 'Send Gift',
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

class _GiftCategoryChip extends StatelessWidget {
  const _GiftCategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(color: selected ? scheme.onPrimary : null),
      ),
      selected: selected,
      selectedColor: scheme.primary,
      onSelected: (_) => onSelected(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
