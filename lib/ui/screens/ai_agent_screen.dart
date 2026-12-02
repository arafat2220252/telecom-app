import 'dart:async';
import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../controllers/action_result.dart';
import '../../controllers/home_controller.dart';
import '../../services/ai_agent_service.dart';
import '../../services/app_integrations_config.dart';
import '../../theme/app_theme.dart';
import '../components/integrations_settings_sheet.dart';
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
    this.providerBadge,
    this.task,
    this.actionLabel,
    this.actionType,
  });

  final String id;
  final String text;
  final bool isUser;
  final String? providerBadge;
  final AiTaskCommand? task;
  final String? actionLabel;
  final AiQuickActionType? actionType;
}

class AiAgentScreen extends StatefulWidget {
  const AiAgentScreen({
    super.key,
    required this.state,
    required this.onNavigateAction,
    this.onExecuteTask,
    this.aiAgentService,
    required this.onBack,
  });

  final HomeState state;
  final ValueChanged<AiQuickActionType> onNavigateAction;
  final FutureOr<ActionResult> Function(AiTaskCommand task)? onExecuteTask;
  final AiAgentService? aiAgentService;
  final VoidCallback onBack;

  @override
  State<AiAgentScreen> createState() => _AiAgentScreenState();
}

class _AiAgentScreenState extends State<AiAgentScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbController;
  late final TextEditingController _promptController;
  late final ScrollController _scrollController;
  late final AiAgentService _aiService;
  final _config = AppIntegrationsConfig.instance;
  final List<AiChatMessage> _messages = [];
  bool _isThinking = false;
  bool _isExecutingTask = false;

  static const _quickPrompts = [
    'Check my balance',
    'Recharge 100 tk via SSLCommerz',
    'Buy 50 GB deal',
    'Make flexiplan 5 GB 100 mins',
    'Pay DESCO bill 150 tk',
    'Claim 20 tk emergency loan',
    'Redeem GP Points',
    'Profile setup',
  ];

  @override
  void initState() {
    super.initState();
    _aiService = widget.aiAgentService ?? AiAgentService();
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
            'Hi $firstName! I am your MYGP AI Agent. Connect a free Gemini or Groq API key in settings for live LLM reasoning, or ask me directly to recharge via SSLCommerz, buy packs, build Flexiplan, pay bills, or check your account.',
        isUser: false,
        providerBadge: _config.hasLiveAiKey
            ? _config.aiProvider.shortLabel
            : 'Smart Local Agent',
        actionLabel: !widget.state.user.profileCompleted
            ? 'Complete Profile (+100 pts)'
            : 'Top Up via SSLCommerz',
        actionType: !widget.state.user.profileCompleted
            ? AiQuickActionType.profileSetup
            : AiQuickActionType.recharge,
      ),
    );
  }

  @override
  void dispose() {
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

  Future<void> _submitQuery(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty || _isThinking) return;
    _promptController.clear();

    final historySnapshot = _messages
        .where((m) => m.id != 'welcome')
        .map(
          (m) => {
            'role': m.isUser ? 'user' : 'assistant',
            'text': m.text,
          },
        )
        .toList();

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

    final reply = await _aiService.ask(
      query: query,
      state: widget.state,
      history: historySnapshot,
    );
    if (!mounted) return;

    final task = reply.task;
    AiQuickActionType? fallbackNav;
    if (task != null && task.type == AiTaskType.openScreen) {
      fallbackNav = _mapScreenTarget(task.screenTarget);
    }

    setState(() {
      _isThinking = false;
      _messages.add(
        AiChatMessage(
          id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
          text: reply.errorNote != null
              ? '${reply.replyText}\n\n(${reply.errorNote})'
              : reply.replyText,
          isUser: false,
          providerBadge: reply.providerUsed,
          task: (task != null && task.type != AiTaskType.openScreen)
              ? task
              : null,
          actionLabel: task?.actionLabel,
          actionType: fallbackNav,
        ),
      );
    });
    _scrollToBottom();
  }

  AiQuickActionType _mapScreenTarget(String? target) {
    switch ((target ?? '').toLowerCase()) {
      case 'recharge':
        return AiQuickActionType.recharge;
      case 'flashdeal':
        return AiQuickActionType.flashDeal;
      case 'giftpack':
        return AiQuickActionType.giftPack;
      case 'gppoints':
        return AiQuickActionType.gpPoints;
      case 'emergency':
        return AiQuickActionType.emergency;
      case 'profilesetup':
        return AiQuickActionType.profileSetup;
      default:
        return AiQuickActionType.flexiplan;
    }
  }

  Future<void> _handleTaskTap(AiTaskCommand task) async {
    if (_isExecutingTask) return;
    if (widget.onExecuteTask == null) {
      if (task.type == AiTaskType.recharge) {
        widget.onNavigateAction(AiQuickActionType.recharge);
      } else if (task.type == AiTaskType.buyPack) {
        widget.onNavigateAction(AiQuickActionType.flashDeal);
      } else if (task.type == AiTaskType.createFlexiplan) {
        widget.onNavigateAction(AiQuickActionType.flexiplan);
      } else if (task.type == AiTaskType.giftPack) {
        widget.onNavigateAction(AiQuickActionType.giftPack);
      } else if (task.type == AiTaskType.redeemPoints) {
        widget.onNavigateAction(AiQuickActionType.gpPoints);
      } else {
        widget.onNavigateAction(AiQuickActionType.emergency);
      }
      return;
    }

    setState(() => _isExecutingTask = true);
    final res = await widget.onExecuteTask!(task);
    if (!mounted) return;
    setState(() {
      _isExecutingTask = false;
      _messages.add(
        AiChatMessage(
          id: 'exec_${DateTime.now().microsecondsSinceEpoch}',
          text: res.isSuccess
              ? 'Task completed: ${res.message}'
              : 'Task could not complete: ${res.message}',
          isUser: false,
          providerBadge: res.isSuccess ? 'Action Executed' : 'Action Notice',
        ),
      );
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _config,
      builder: (context, _) {
        final activeAiLabel = _config.hasLiveAiKey
            ? '${_config.aiProvider.shortLabel} (${_config.aiModel})'
            : 'Smart Local Agent (Tap key icon to add free Gemini/Groq key)';

        return Scaffold(
          body: Column(
            children: [
              WalletTopBar(
                title: 'myGP AI Agent',
                subtitle: activeAiLabel,
                onBack: widget.onBack,
                actions: [
                  IconButton(
                    key: const Key('ai_api_settings_button'),
                    tooltip: 'Configure Free AI API Key',
                    onPressed: () => showIntegrationsSettingsSheet(
                      context,
                      initialSection: SettingsFocusSection.ai,
                    ),
                    icon: Icon(
                      CupertinoIcons.slider_horizontal_3,
                      size: 19,
                      color: _config.hasLiveAiKey
                          ? AppColors.gpGreenAccent
                          : scheme.primary,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: WalletGradientCard(
                  colors: const [
                    AppColors.walletNavyDeep,
                    AppColors.walletNavyMid,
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
                                final phase =
                                    _orbController.value * 2 * math.pi;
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
                            Row(
                              children: [
                                Text(
                                  _config.hasLiveAiKey
                                      ? _config.aiProvider.shortLabel
                                          .toUpperCase()
                                      : 'MYGP AI AGENT',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color:
                                        Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => showIntegrationsSettingsSheet(
                                    context,
                                    initialSection: SettingsFocusSection.ai,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: _config.hasLiveAiKey
                                          ? AppColors.gpGreenAccent
                                              .withValues(alpha: 0.35)
                                          : Colors.white
                                              .withValues(alpha: 0.16),
                                    ),
                                    child: Text(
                                      _config.hasLiveAiKey
                                          ? 'API ACTIVE'
                                          : '+ ADD FREE KEY',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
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
                      isBusy: _isExecutingTask,
                      onActionClick: widget.onNavigateAction,
                      onExecuteTask: _handleTaskTap,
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
                                        color: scheme.primary
                                            .withValues(alpha: 0.25),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      chip,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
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
                                  hintText:
                                      'Ask AI or give a task (recharge, buy pack, pay bill...)',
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
                              onTap:
                                  _promptController.text.trim().isNotEmpty &&
                                          !_isThinking
                                      ? () => _submitQuery(_promptController.text)
                                      : null,
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _promptController.text
                                              .trim()
                                              .isNotEmpty &&
                                          !_isThinking
                                      ? AppColors.walletBlueElectric
                                      : scheme.surfaceContainerHighest,
                                ),
                                child: Icon(
                                  Icons.send_rounded,
                                  size: 20,
                                  color: _promptController.text
                                              .trim()
                                              .isNotEmpty &&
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
      },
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
    required this.isBusy,
    required this.onActionClick,
    required this.onExecuteTask,
  });

  final AiChatMessage message;
  final bool isBusy;
  final ValueChanged<AiQuickActionType> onActionClick;
  final ValueChanged<AiTaskCommand> onExecuteTask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Align(
      alignment:
          message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 315),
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
              if (!message.isUser && message.providerBadge != null) ...[
                Text(
                  message.providerBadge!.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: message.isUser ? Colors.white : scheme.onSurface,
                ),
              ),
              if (!message.isUser && message.task != null) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: isBusy ? null : () => onExecuteTask(message.task!),
                  icon: const Icon(CupertinoIcons.bolt_fill, size: 15),
                  label: Text(
                    message.task!.actionLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0E6E52),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ] else if (!message.isUser &&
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
