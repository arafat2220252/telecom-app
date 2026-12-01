import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../controllers/home_controller.dart';
import '../../theme/app_theme.dart';
import '../components/wallet_components.dart';

enum AiQuickActionType {
  recharge,
  flashDeal,
  giftPack,
  flexiplan,
  gpPoints,
  emergency,
  profileSetup,
}

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    this.actionLabel,
    this.actionType,
  });

  final String id;
  final String text;
  final bool isUser;
  final String? actionLabel;
  final AiQuickActionType? actionType;
}

class AiAgentScreen extends StatefulWidget {
  const AiAgentScreen({
    super.key,
    required this.state,
    required this.onNavigateAction,
    required this.onBack,
  });

  final HomeState state;
  final ValueChanged<AiQuickActionType> onNavigateAction;
  final VoidCallback onBack;

  @override
  State<AiAgentScreen> createState() => _AiAgentScreenState();
}

class _AiAgentScreenState extends State<AiAgentScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbController;
  late final TextEditingController _promptController;
  late final ScrollController _scrollController;
  final List<AiChatMessage> _messages = [];
  bool _isThinking = false;
  Timer? _replyTimer;

  static const _quickPrompts = [
    'Check my balance',
    'Best 5G data deal',
    'Send a gift pack',
    'How to use GP Points',
    'Emergency loan',
    'Profile setup',
  ];

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _promptController = TextEditingController();
    _scrollController = ScrollController();

    final firstName = widget.state.user.name.split(' ').first;
    _messages.add(
      AiChatMessage(
        id: 'welcome',
        text:
            'Hi $firstName! I am your MyGP AI Agent. Ask me about your wallet balance, best 5G data deals, sending gifts, GP Points, or profile setup.',
        isUser: false,
        actionLabel: !widget.state.user.profileCompleted
            ? 'Complete Profile (+100 pts)'
            : 'Top Up Wallet',
        actionType: !widget.state.user.profileCompleted
            ? AiQuickActionType.profileSetup
            : AiQuickActionType.recharge,
      ),
    );
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _orbController.dispose();
    _promptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitQuery(String rawQuery) {
    final query = rawQuery.trim();
    if (query.isEmpty || _isThinking) return;
    _promptController.clear();
    setState(() {
      _messages.add(
        AiChatMessage(
          id: 'u_${DateTime.now().microsecondsSinceEpoch}',
          text: query,
          isUser: true,
        ),
      );
      _isThinking = true;
    });
    _scrollToBottom();

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      final reply = _buildAiReply(query, widget.state);
      setState(() {
        _isThinking = false;
        _messages.add(reply);
      });
      _scrollToBottom();
    });
  }

  AiChatMessage _buildAiReply(String query, HomeState state) {
    final lower = query.toLowerCase();
    final id = 'ai_${DateTime.now().microsecondsSinceEpoch}';
    final bal = state.balanceInfo;

    if (lower.contains('balance') ||
        lower.contains('tk') ||
        lower.contains('money')) {
      return AiChatMessage(
        id: id,
        text:
            'Your main balance is Tk ${bal.mainBalanceBdt.toStringAsFixed(2)} (${bal.mainBalanceExpiry}). You have ${(bal.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB data, ${bal.minutesRemaining} voice mins, and ${bal.smsRemaining} SMS left. Emergency due is Tk ${bal.emergencyBalanceBdt.toStringAsFixed(0)}.',
        isUser: false,
        actionLabel: 'Top Up Wallet',
        actionType: AiQuickActionType.recharge,
      );
    }
    if (lower.contains('deal') ||
        lower.contains('5g') ||
        lower.contains('data') ||
        lower.contains('pack') ||
        lower.contains('internet')) {
      return AiChatMessage(
        id: id,
        text:
            "Today's top recommendation is the 50 GB Flash Deal Pack (15 Days) for Tk 299 instead of Tk 499 (40% off) plus 100 bonus GP Points!",
        isUser: false,
        actionLabel: 'Grab 50 GB Deal',
        actionType: AiQuickActionType.flashDeal,
      );
    }
    if (lower.contains('gift') ||
        lower.contains('friend') ||
        lower.contains('share')) {
      return AiChatMessage(
        id: id,
        text:
            'You can send any internet, minute, or combo pack as a gift with a personal note, or build a custom Flexiplan gift for any GP number.',
        isUser: false,
        actionLabel: 'Open Gift Store',
        actionType: AiQuickActionType.giftPack,
      );
    }
    if (lower.contains('point') ||
        lower.contains('reward') ||
        lower.contains('star')) {
      return AiChatMessage(
        id: id,
        text:
            'You have ${state.user.gpPoints} GP Points (${state.user.starStatus}). You can redeem 450 points for 1 GB Free Data or unlock Platinum Star perks!',
        isUser: false,
        actionLabel: 'Redeem GP Points',
        actionType: AiQuickActionType.gpPoints,
      );
    }
    if (lower.contains('loan') || lower.contains('emergency')) {
      return AiChatMessage(
        id: id,
        text:
            'Your current emergency balance due is Tk ${bal.emergencyBalanceBdt.toStringAsFixed(0)} out of Tk 100 limit. You can claim instant Tk 20 - Tk 50 emergency credit anytime.',
        isUser: false,
        actionLabel: 'Open Emergency Balance',
        actionType: AiQuickActionType.emergency,
      );
    }
    if (lower.contains('profile') ||
        lower.contains('setup') ||
        lower.contains('email') ||
        lower.contains('account')) {
      final status = state.user.profileCompleted
          ? '100% completed'
          : 'pending email & auto-pay setup (earn +100 GP Points)';
      return AiChatMessage(
        id: id,
        text:
            'Your profile for ${state.user.name} (${state.user.phoneNumber}) is currently $status. Customize your avatar theme, email, and Auto-Pay in Profile Setup.',
        isUser: false,
        actionLabel: 'Open Profile Setup',
        actionType: AiQuickActionType.profileSetup,
      );
    }
    if (lower.contains('flexi') || lower.contains('custom')) {
      return AiChatMessage(
        id: id,
        text:
            'Flexiplan lets you pick exact MB/GB, voice minutes, SMS, and validity days for yourself or as a gift.',
        isUser: false,
        actionLabel: 'Launch Flexiplan',
        actionType: AiQuickActionType.flexiplan,
      );
    }
    return AiChatMessage(
      id: id,
      text:
          "I checked your wallet (Tk ${bal.mainBalanceBdt.toStringAsFixed(2)}, ${(bal.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB left). Try asking about '5G data deal', 'gift pack', 'GP Points', or 'profile setup'.",
      isUser: false,
      actionLabel: 'Explore Flexiplan',
      actionType: AiQuickActionType.flexiplan,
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
            title: 'MyGP AI Agent',
            subtitle: 'Smart 24/7 wallet & plan assistant',
            onBack: widget.onBack,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WalletGradientCard(
              colors: const [
                AppColors.walletNavyDeep,
                AppColors.walletPurpleAccent,
                AppColors.walletBlueElectric,
              ],
              child: Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _orbController,
                          builder: (context, _) {
                            final phase = _orbController.value * 2 * math.pi;
                            return CustomPaint(
                              size: const Size(58, 58),
                              painter: _AiOrbPainter(phase: phase),
                            );
                          },
                        ),
                        const WalletIconBadge(
                          icon: Icons.auto_awesome_rounded,
                          tint: Colors.white,
                          size: 38,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MYGP AI ASSISTANT',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        Text(
                          'Tk ${widget.state.balanceInfo.mainBalanceBdt.toStringAsFixed(2)}  |  ${(widget.state.balanceInfo.internetVolumeMb / 1024.0).toStringAsFixed(1)} GB  |  ${widget.state.user.gpPoints} pts',
                          style: theme.textTheme.titleSmall?.copyWith(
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
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              itemCount: _messages.length + (_isThinking ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (_isThinking && index == _messages.length) {
                  return AnimatedBuilder(
                    animation: _orbController,
                    builder: (context, _) {
                      return _AiTypingIndicator(
                        phase: _orbController.value * 2 * math.pi,
                      );
                    },
                  );
                }
                final msg = _messages[index];
                return _AiChatBubble(
                  message: msg,
                  onActionClick: widget.onNavigateAction,
                );
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(
                top: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                  width: 0.8,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _quickPrompts.map((chip) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => _submitQuery(chip),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: scheme.primaryContainer
                                      .withValues(alpha: 0.7),
                                  border: Border.all(
                                    color:
                                        scheme.primary.withValues(alpha: 0.25),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  chip,
                                  style: theme.textTheme.labelMedium?.copyWith(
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _promptController,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: _submitQuery,
                            textInputAction: TextInputAction.send,
                            decoration: InputDecoration(
                              hintText: 'Ask AI about packs, balance, gifts...',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _promptController.text.trim().isNotEmpty &&
                                  !_isThinking
                              ? () => _submitQuery(_promptController.text)
                              : null,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _promptController.text.trim().isNotEmpty &&
                                      !_isThinking
                                  ? AppColors.walletBlueElectric
                                  : scheme.surfaceContainerHighest,
                            ),
                            child: Icon(
                              Icons.send_rounded,
                              size: 20,
                              color: _promptController.text.trim().isNotEmpty &&
                                      !_isThinking
                                  ? Colors.white
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiOrbPainter extends CustomPainter {
  const _AiOrbPainter({required this.phase});
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.42),
            AppColors.walletSkyAccent.withValues(alpha: 0.2),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawCircle(
      center,
      radius * 0.82,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final dotX = center.dx + math.cos(phase) * (radius * 0.82);
    final dotY = center.dy + math.sin(phase) * (radius * 0.82);
    canvas.drawCircle(
      Offset(dotX, dotY),
      4,
      Paint()..color = AppColors.gpGreenAccent,
    );
  }

  @override
  bool shouldRepaint(covariant _AiOrbPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

class _AiChatBubble extends StatelessWidget {
  const _AiChatBubble({
    required this.message,
    required this.onActionClick,
  });

  final AiChatMessage message;
  final ValueChanged<AiQuickActionType> onActionClick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Align(
      alignment:
          message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 310),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: message.isUser
                ? AppColors.walletBlueElectric
                : scheme.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(message.isUser ? 20 : 6),
              bottomRight: Radius.circular(message.isUser ? 6 : 20),
            ),
            border: message.isUser
                ? null
                : Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: message.isUser ? Colors.white : scheme.onSurface,
                ),
              ),
              if (!message.isUser &&
                  message.actionLabel != null &&
                  message.actionType != null) ...[
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => onActionClick(message.actionType!),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.walletNavyMid,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    message.actionLabel!,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AiTypingIndicator extends StatelessWidget {
  const _AiTypingIndicator({required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: scheme.surface,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...List.generate(3, (i) {
              final lift = math.sin(phase * 3 + i * 1.1) * 3;
              return Transform.translate(
                offset: Offset(0, lift),
                child: Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gpCyanPrimary,
                  ),
                ),
              );
            }),
            Text(
              'AI thinking...',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
