import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../controllers/action_result.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.fnfNumbers,
    required this.onAddFnf,
    required this.onRemoveFnf,
    required this.onSaveProfileSetup,
    required this.onLogout,
    required this.onBack,
  });

  final User user;
  final List<String> fnfNumbers;
  final ActionResult Function(String) onAddFnf;
  final ValueChanged<String> onRemoveFnf;
  final ActionResult Function({
    required String name,
    required String email,
    required String userType,
    required int avatarColorIndex,
    required bool autoPayEnabled,
  }) onSaveProfileSetup;
  final VoidCallback onLogout;
  final VoidCallback onBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _fnfController;

  late String _userTypeInput;
  late int _avatarColorIndex;
  late bool _autoPayEnabled;

  String? _statusText;
  String? _setupMessage;
  bool _setupIsError = false;

  static const _avatarPalette = [
    AppColors.walletBlueElectric,
    AppColors.gpGreenAccent,
    AppColors.walletPurpleAccent,
    AppColors.gpOrangeAccent,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _fnfController = TextEditingController();
    _userTypeInput = widget.user.userType;
    _avatarColorIndex = widget.user.avatarColorIndex;
    _autoPayEnabled = widget.user.autoPayEnabled;
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.name != widget.user.name) {
      _nameController.text = widget.user.name;
    }
    if (oldWidget.user.email != widget.user.email) {
      _emailController.text = widget.user.email;
    }
    if (oldWidget.user.userType != widget.user.userType) {
      _userTypeInput = widget.user.userType;
    }
    if (oldWidget.user.avatarColorIndex != widget.user.avatarColorIndex) {
      _avatarColorIndex = widget.user.avatarColorIndex;
    }
    if (oldWidget.user.autoPayEnabled != widget.user.autoPayEnabled) {
      _autoPayEnabled = widget.user.autoPayEnabled;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _fnfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeAvatarColor = _avatarPalette[
        _avatarColorIndex.clamp(0, _avatarPalette.length - 1)];

    final completedSteps = [
      _nameController.text.trim().length >= 2,
      widget.user.phoneNumber.isNotEmpty,
      _emailController.text.trim().contains('@'),
      _autoPayEnabled || widget.user.profileCompleted,
    ].where((e) => e).length;
    final completionProgress = (completedSteps / 4.0).clamp(0.25, 1.0);
    final completionPercent = (completionProgress * 100).round();

    final trimmedName = _nameController.text.trim();
    final avatarLetters = trimmedName.isEmpty
        ? 'GP'
        : (trimmedName.length >= 2
            ? trimmedName.substring(0, 2).toUpperCase()
            : trimmedName.toUpperCase());

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Profile & Setup',
            subtitle: 'Personalize wallet, SIM & F&F contacts',
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                WalletGradientCard(
                  colors: [
                    AppColors.walletNavyDeep,
                    AppColors.walletNavyMid,
                    activeAvatarColor,
                  ],
                  child: Row(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.75),
                            width: 2,
                          ),
                          gradient: LinearGradient(
                            colors: [
                              activeAvatarColor,
                              Colors.white.withValues(alpha: 0.28),
                            ],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          avatarLetters,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.user.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${widget.user.phoneNumber}  |  ${widget.user.userType}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: AppColors.walletGoldAccent,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${widget.user.starStatus}  |  ${widget.user.gpPoints} pts',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                WalletSurfaceCard(
                  borderColor: activeAvatarColor.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                WalletIconBadge(
                                  icon: Icons.manage_accounts_rounded,
                                  tint: activeAvatarColor,
                                  size: 42,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Profile Setup',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        widget.user.profileCompleted
                                            ? '100% Verified Profile'
                                            : 'Complete setup to earn +100 GP Points',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: widget.user.profileCompleted
                                              ? AppColors.gpGreenAccent
                                              : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color:
                                  activeAvatarColor.withValues(alpha: 0.14),
                            ),
                            child: Text(
                              '$completionPercent%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: activeAvatarColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: completionProgress,
                          minHeight: 8,
                          color: completionPercent >= 100
                              ? AppColors.gpGreenAccent
                              : activeAvatarColor,
                          backgroundColor:
                              activeAvatarColor.withValues(alpha: 0.14),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Avatar Badge Theme',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(_avatarPalette.length, (index) {
                          final color = _avatarPalette[index];
                          final selected = _avatarColorIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _avatarColorIndex = index),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                  border: selected
                                      ? Border.all(
                                          color: scheme.onSurface,
                                          width: 2.5,
                                        )
                                      : null,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: selected ? 0.18 : 0.06,
                                      ),
                                      blurRadius: selected ? 6 : 2,
                                    ),
                                  ],
                                ),
                                child: selected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      )
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Display Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Recovery Email (optional)',
                          hintText: 'arafat@example.com',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'SIM Connection Mode',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: ['Prepaid', 'Postpaid'].map((mode) {
                          final selected = _userTypeInput == mode;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              label: Text(
                                mode,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                              selected: selected,
                              selectedColor: activeAvatarColor,
                              onSelected: (_) =>
                                  setState(() => _userTypeInput = mode),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Smart Wallet Auto-Pay',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Auto-renew active monthly packs',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _autoPayEnabled,
                            onChanged: (v) =>
                                setState(() => _autoPayEnabled = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: () {
                            final result = widget.onSaveProfileSetup(
                              name: _nameController.text,
                              email: _emailController.text,
                              userType: _userTypeInput,
                              avatarColorIndex: _avatarColorIndex,
                              autoPayEnabled: _autoPayEnabled,
                            );
                            setState(() {
                              _setupIsError = result.isFailure;
                              _setupMessage = result.message;
                            });
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: activeAvatarColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Save Profile Setup',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (_setupMessage != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: _setupIsError
                                ? scheme.errorContainer
                                : AppColors.gpGreenAccent
                                    .withValues(alpha: 0.14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: _setupIsError
                                    ? scheme.error
                                    : AppColors.gpGreenAccent,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _setupMessage!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: _setupIsError
                                        ? scheme.error
                                        : scheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                        'SIM & Connection Details',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ProfileDetailRow(
                        label: 'Connection Type',
                        value: widget.user.userType,
                      ),
                      const _ProfileDetailRow(
                        label: 'Network',
                        value: '4G+ / 5G Ready',
                      ),
                      _ProfileDetailRow(
                        label: 'NID Verification',
                        value:
                            widget.user.nidVerified ? 'Verified' : 'Pending',
                      ),
                      _ProfileDetailRow(
                        label: 'F&F Limit',
                        value: '${widget.fnfNumbers.length} / 5 Numbers',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Friends & Family (F&F) List',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _fnfController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Add F&F number',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: () {
                          final res = widget.onAddFnf(_fnfController.text);
                          setState(() {
                            _statusText = res.message;
                            if (res.isSuccess) {
                              _fnfController.clear();
                            }
                          });
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.gpCyanPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Icon(Icons.add_rounded),
                      ),
                    ),
                  ],
                ),
                if (_statusText != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _statusText!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(12),
                  child: widget.fnfNumbers.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            'No F&F numbers added',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : Column(
                          children: List.generate(widget.fnfNumbers.length,
                              (index) {
                            final number = widget.fnfNumbers[index];
                            return Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${index + 1}. $number',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          widget.onRemoveFnf(number),
                                      icon: Icon(
                                        Icons.delete_rounded,
                                        color: scheme.error,
                                      ),
                                    ),
                                  ],
                                ),
                                if (index < widget.fnfNumbers.length - 1)
                                  const Divider(height: 1),
                              ],
                            );
                          }),
                        ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: widget.onLogout,
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(Icons.logout_rounded, color: scheme.error),
                    label: Text(
                      'Log Out',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.error,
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

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
