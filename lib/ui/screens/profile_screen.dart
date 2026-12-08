import 'dart:convert';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../models/user.dart';
import '../../services/profile_photo_picker_service.dart';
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
    this.esimActive = true,
    this.roamingEnabled = false,
    this.photoPickerService = const ProfilePhotoPickerService(),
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
    String? avatarStyle,
    int? avatarSeed,
    String? avatarPhotoBase64,
  }) onSaveProfileSetup;
  final VoidCallback onLogout;
  final VoidCallback onBack;
  final bool esimActive;
  final bool roamingEnabled;
  final ProfilePhotoPickerService photoPickerService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _fnfController;

  late String _userTypeInput;
  late int _avatarColorIndex;
  late String _avatarStyle;
  late int _avatarSeed;
  late String _avatarPhotoBase64;
  late bool _autoPayEnabled;
  late int _avatarCategory; // 0: Photo/Portrait, 1: AI Avatar, 2: Monogram

  String? _statusText;
  String? _setupMessage;
  bool _setupIsError = false;
  bool _pickingPhoto = false;

  static const _aiStyles = [
    (id: 'ai_cyber', label: 'Cyber Core'),
    (id: 'ai_aurora', label: 'Aurora Wave'),
    (id: 'ai_quantum', label: 'Quantum'),
    (id: 'ai_prism', label: 'Prism'),
  ];

  static const _portraitStyles = [
    (id: 'portrait_exec', label: 'Executive'),
    (id: 'portrait_studio', label: 'Studio'),
    (id: 'portrait_minimal', label: 'Minimal'),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _fnfController = TextEditingController();
    _userTypeInput = widget.user.userType;
    _avatarColorIndex = widget.user.avatarColorIndex;
    _avatarStyle = widget.user.avatarStyle;
    _avatarSeed = widget.user.avatarSeed;
    _avatarPhotoBase64 = widget.user.avatarPhotoBase64;
    _autoPayEnabled = widget.user.autoPayEnabled;
    _avatarCategory = _categoryForStyle(_avatarStyle);
    if (_avatarPhotoBase64.isEmpty && _avatarStyle == 'photo') {
      _loadCachedDevicePhoto();
    }
  }

  Future<void> _loadCachedDevicePhoto() async {
    final bytes = await widget.photoPickerService.loadLocalProfilePhoto(
      widget.user.phoneNumber,
    );
    if (!mounted || bytes == null || bytes.isEmpty) return;
    setState(() {
      _avatarPhotoBase64 = base64Encode(bytes);
      _avatarStyle = 'photo';
      _avatarCategory = 0;
    });
  }

  int _categoryForStyle(String style) {
    if (style == 'photo' || style.startsWith('portrait_')) return 0;
    if (style.startsWith('ai_')) return 1;
    return 2;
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
    if (oldWidget.user.avatarStyle != widget.user.avatarStyle) {
      _avatarStyle = widget.user.avatarStyle;
      _avatarCategory = _categoryForStyle(_avatarStyle);
    }
    if (oldWidget.user.avatarSeed != widget.user.avatarSeed) {
      _avatarSeed = widget.user.avatarSeed;
    }
    if (oldWidget.user.avatarPhotoBase64 != widget.user.avatarPhotoBase64) {
      _avatarPhotoBase64 = widget.user.avatarPhotoBase64;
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

  Future<void> _pickDevicePhoto() async {
    setState(() {
      _pickingPhoto = true;
      _setupMessage = null;
    });
    final bytes = await widget.photoPickerService.pickProfilePhoto();
    if (bytes != null && bytes.isNotEmpty) {
      await widget.photoPickerService.saveLocalProfilePhoto(
        widget.user.phoneNumber,
        bytes,
      );
    }
    if (!mounted) return;
    setState(() {
      _pickingPhoto = false;
      if (bytes != null && bytes.isNotEmpty) {
        _avatarPhotoBase64 = base64Encode(bytes);
        _avatarStyle = 'photo';
        _avatarCategory = 0;
        _setupIsError = false;
        _setupMessage =
            'Photo loaded from device storage & cached. Tap Save Profile Setup to sync.';
      } else {
        _setupIsError = false;
        _setupMessage =
            'No local image selected. Pick from device storage or choose a Studio Portrait below.';
      }
    });
  }

  void _generateNextAiAvatar() {
    final nextSeed = (_avatarSeed * 17 + math.Random().nextInt(89) + 11) % 9999;
    setState(() {
      _avatarCategory = 1;
      if (!_avatarStyle.startsWith('ai_')) {
        _avatarStyle = 'ai_cyber';
      }
      _avatarSeed = nextSeed;
      _setupIsError = false;
      _setupMessage = 'Generated AI avatar variant #$nextSeed.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeAvatarColor = UserAvatarWidget.avatarPalette[
        _avatarColorIndex.clamp(0, UserAvatarWidget.avatarPalette.length - 1)];

    final hasCustomAvatar = _avatarStyle != 'initials' ||
        _avatarPhotoBase64.isNotEmpty ||
        _avatarColorIndex != 0;
    final completedSteps = [
      _nameController.text.trim().length >= 2,
      widget.user.phoneNumber.isNotEmpty,
      _emailController.text.trim().contains('@'),
      _autoPayEnabled || hasCustomAvatar || widget.user.profileCompleted,
    ].where((e) => e).length;
    final completionProgress = (completedSteps / 4.0).clamp(0.25, 1.0);
    final completionPercent = (completionProgress * 100).round();

    final previewUser = widget.user.copyWith(
      name: _nameController.text.trim().isEmpty
          ? widget.user.name
          : _nameController.text.trim(),
      userType: _userTypeInput,
      avatarColorIndex: _avatarColorIndex,
      avatarStyle: _avatarStyle,
      avatarSeed: _avatarSeed,
      avatarPhotoBase64: _avatarPhotoBase64,
    );

    return Scaffold(
      body: Column(
        children: [
          WalletTopBar(
            title: 'Profile & Avatar Studio',
            subtitle: 'Identity, photo setup & SIM security details',
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // Clean Hero Identity Banner
                WalletGradientCard(
                  colors: [
                    AppColors.walletNavyDeep,
                    AppColors.walletNavyMid,
                    activeAvatarColor,
                  ],
                  child: Row(
                    children: [
                      UserAvatarWidget(
                        user: previewUser,
                        size: 64,
                        showLiveActivity: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              previewUser.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.user.phoneNumber}  |  $_userTypeInput',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _HeroBadgeChip(
                                  icon: CupertinoIcons.star_fill,
                                  iconColor: AppColors.walletGoldAccent,
                                  label:
                                      '${widget.user.starStatus} | ${widget.user.gpPoints} pts',
                                ),
                                _HeroBadgeChip(
                                  icon: CupertinoIcons.checkmark_shield_fill,
                                  iconColor: AppColors.gpGreenAccent,
                                  label: widget.user.nidVerified
                                      ? 'KYC Verified'
                                      : 'KYC Pending',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Cleaner Profile Setup & Avatar Studio Card
                WalletSurfaceCard(
                  borderColor: activeAvatarColor.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              WalletIconBadge(
                                icon: CupertinoIcons.person_crop_square,
                                tint: activeAvatarColor,
                                size: 38,
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Avatar & Profile Setup',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    widget.user.profileCompleted
                                        ? 'Verified profile active'
                                        : 'Finish email & avatar for +100 pts',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: widget.user.profileCompleted
                                          ? AppColors.gpGreenAccent
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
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
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: completionProgress,
                          minHeight: 6,
                          color: completionPercent >= 100
                              ? AppColors.gpGreenAccent
                              : activeAvatarColor,
                          backgroundColor:
                              activeAvatarColor.withValues(alpha: 0.14),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Clean 3-mode avatar selector
                      Text(
                        'Avatar Mode',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _ModeTabButton(
                              label: 'Profile Photo',
                              icon: CupertinoIcons.camera,
                              selected: _avatarCategory == 0,
                              accent: activeAvatarColor,
                              onTap: () {
                                setState(() {
                                  _avatarCategory = 0;
                                  if (_avatarPhotoBase64.isNotEmpty) {
                                    _avatarStyle = 'photo';
                                  } else if (!_avatarStyle
                                      .startsWith('portrait_')) {
                                    _avatarStyle = 'portrait_exec';
                                  }
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ModeTabButton(
                              label: 'AI Avatar',
                              icon: CupertinoIcons.sparkles,
                              selected: _avatarCategory == 1,
                              accent: activeAvatarColor,
                              onTap: () {
                                setState(() {
                                  _avatarCategory = 1;
                                  if (!_avatarStyle.startsWith('ai_')) {
                                    _avatarStyle = 'ai_cyber';
                                  }
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ModeTabButton(
                              label: 'Monogram',
                              icon: CupertinoIcons.textformat_abc,
                              selected: _avatarCategory == 2,
                              accent: activeAvatarColor,
                              onTap: () {
                                setState(() {
                                  _avatarCategory = 2;
                                  _avatarStyle = 'initials';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (_avatarCategory == 0) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: scheme.outlineVariant
                                  .withValues(alpha: 0.7),
                            ),
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.28),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _pickingPhoto
                                          ? null
                                          : _pickDevicePhoto,
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      icon: _pickingPhoto
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              CupertinoIcons.photo,
                                              size: 16,
                                            ),
                                      label: Text(
                                        _avatarPhotoBase64.isNotEmpty
                                            ? 'Change Photo'
                                            : 'Upload Profile Photo',
                                      ),
                                    ),
                                  ),
                                  if (_avatarPhotoBase64.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    IconButton(
                                      tooltip: 'Remove photo',
                                      onPressed: () {
                                        widget.photoPickerService
                                            .clearLocalProfilePhoto(
                                          widget.user.phoneNumber,
                                        );
                                        setState(() {
                                          _avatarPhotoBase64 = '';
                                          _avatarStyle = 'portrait_exec';
                                        });
                                      },
                                      icon: Icon(
                                        CupertinoIcons.trash,
                                        size: 18,
                                        color: scheme.error,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Or select a crisp studio portrait:',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: _portraitStyles.map((item) {
                                  final selected = _avatarStyle == item.id;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: GestureDetector(
                                        onTap: () => setState(
                                            () => _avatarStyle = item.id),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: selected
                                                  ? activeAvatarColor
                                                  : scheme.outlineVariant,
                                              width: selected ? 1.8 : 1.0,
                                            ),
                                            color: selected
                                                ? activeAvatarColor
                                                    .withValues(alpha: 0.12)
                                                : scheme.surface,
                                          ),
                                          child: Column(
                                            children: [
                                              UserAvatarWidget(
                                                user: previewUser,
                                                size: 38,
                                                overrideStyle: item.id,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.label,
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ] else if (_avatarCategory == 1) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: scheme.outlineVariant
                                  .withValues(alpha: 0.7),
                            ),
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.28),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: _aiStyles.map((item) {
                                  final selected = _avatarStyle == item.id;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: GestureDetector(
                                        onTap: () => setState(
                                            () => _avatarStyle = item.id),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: selected
                                                  ? activeAvatarColor
                                                  : scheme.outlineVariant,
                                              width: selected ? 1.8 : 1.0,
                                            ),
                                            color: selected
                                                ? activeAvatarColor
                                                    .withValues(alpha: 0.12)
                                                : scheme.surface,
                                          ),
                                          child: Column(
                                            children: [
                                              UserAvatarWidget(
                                                user: previewUser,
                                                size: 38,
                                                overrideStyle: item.id,
                                                overrideSeed: _avatarSeed,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.label,
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  fontSize: 10,
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                key: const Key('generate_ai_avatar_button'),
                                onPressed: _generateNextAiAvatar,
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(
                                  CupertinoIcons.sparkles,
                                  size: 16,
                                ),
                                label: Text(
                                  'Generate AI Avatar (Seed #$_avatarSeed)',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Row(
                          children: List.generate(
                            UserAvatarWidget.avatarPalette.length,
                            (index) {
                              final color =
                                  UserAvatarWidget.avatarPalette[index];
                              final selected = _avatarColorIndex == index;
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _avatarColorIndex = index),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(9),
                                      color: color,
                                      border: selected
                                          ? Border.all(
                                              color: scheme.onSurface,
                                              width: 2.2,
                                            )
                                          : null,
                                    ),
                                    child: selected
                                        ? const Icon(
                                            CupertinoIcons.check_mark,
                                            color: Colors.white,
                                            size: 16,
                                          )
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Recovery Email',
                          hintText: 'arafat@example.com',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'SIM Plan Type',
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
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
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
                                  'Smart Auto-Pay',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Automatically renew monthly data & voice',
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
                        height: 48,
                        child: FilledButton(
                          onPressed: () {
                            final result = widget.onSaveProfileSetup(
                              name: _nameController.text,
                              email: _emailController.text,
                              userType: _userTypeInput,
                              avatarColorIndex: _avatarColorIndex,
                              autoPayEnabled: _autoPayEnabled,
                              avatarStyle: _avatarStyle,
                              avatarSeed: _avatarSeed,
                              avatarPhotoBase64: _avatarPhotoBase64,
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
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Save Profile Setup',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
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
                            borderRadius: BorderRadius.circular(10),
                            color: _setupIsError
                                ? scheme.errorContainer
                                : AppColors.gpGreenAccent
                                    .withValues(alpha: 0.14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _setupIsError
                                    ? CupertinoIcons.exclamationmark_circle
                                    : CupertinoIcons.checkmark_seal_fill,
                                size: 17,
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
                const SizedBox(height: 16),

                // Useful SIM, Security & Account Details Card
                WalletSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const WalletIconBadge(
                            icon: CupertinoIcons.shield_lefthalf_fill,
                            tint: AppColors.gpCyanPrimary,
                            size: 36,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'SIM, Security & Useful Details',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ProfileDetailRow(
                        label: 'MSISDN Number',
                        value: '+880 ${widget.user.phoneNumber}',
                      ),
                      _ProfileDetailRow(
                        label: 'SIM Mode & Radio',
                        value: '${widget.user.userType} | 5G SA Ready',
                      ),
                      _ProfileDetailRow(
                        label: 'Digital eSIM Profile',
                        value: widget.esimActive ? 'Active (eSIM-01)' : 'Standby',
                      ),
                      _ProfileDetailRow(
                        label: 'International Roaming',
                        value: widget.roamingEnabled ? 'Enabled' : 'Disabled',
                      ),
                      _ProfileDetailRow(
                        label: 'NID Biometric KYC',
                        value: widget.user.nidVerified
                            ? 'Verified (100%)'
                            : 'Pending',
                      ),
                      _ProfileDetailRow(
                        label: 'F&F Family Slots',
                        value: '${widget.fnfNumbers.length} / 5 Configured',
                      ),
                      _ProfileDetailRow(
                        label: 'Account Validity',
                        value: 'Active till 28 Dec 2026',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Friends & Family (F&F) List',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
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
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 52,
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
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Icon(CupertinoIcons.add, size: 18),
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
                                        CupertinoIcons.trash,
                                        size: 18,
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
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: widget.onLogout,
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(
                      CupertinoIcons.square_arrow_right,
                      size: 18,
                      color: scheme.error,
                    ),
                    label: Text(
                      'Log Out',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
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

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected
                ? accent
                : scheme.outlineVariant.withValues(alpha: 0.75),
            width: selected ? 1.4 : 0.9,
          ),
          color: selected
              ? accent.withValues(alpha: 0.14)
              : scheme.surface,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? accent : scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? accent : scheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadgeChip extends StatelessWidget {
  const _HeroBadgeChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        color: Colors.white.withValues(alpha: 0.16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
