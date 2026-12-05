import 'package:flutter/material.dart';
import '../config/abot_config.dart';
import '../models/chat_message.dart';
import '../services/abot_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/ecobot_logo.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/welcome_hero.dart';

enum _ConnectionState { checking, connected, offline }

/// Halaman utama percakapan dengan chatbot `abot`.
class ChatScreen extends StatefulWidget {
  final AbotService? service;
  final AbotConfig? initialConfig;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final bool checkConnectionOnInit;

  const ChatScreen({
    super.key,
    this.service,
    this.initialConfig,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.checkConnectionOnInit = true,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final AbotService _service;
  late final bool _ownsService;
  late final AbotConfig _config;

  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();

  bool _isSending = false;
  bool _showQuickBar = true;
  _ConnectionState _connectionState = _ConnectionState.checking;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? AbotService();
    _config = widget.initialConfig ?? AbotConfig.defaults();

    if (widget.checkConnectionOnInit) {
      _verifyConnection();
    } else {
      _connectionState = _ConnectionState.connected;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<bool> _verifyConnection() async {
    setState(() => _connectionState = _ConnectionState.checking);
    final ok = await _service.checkConnection(_config);
    if (!mounted) return ok;
    setState(() {
      _connectionState = ok
          ? _ConnectionState.connected
          : _ConnectionState.offline;
    });
    return ok;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _sendPrompt([String? presetText]) async {
    final text = (presetText ?? _textController.text).trim();
    if (text.isEmpty || _isSending) return;

    if (presetText == null) {
      _textController.clear();
    }

    final userMsg = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      sender: MessageSender.user,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final result = await _service.sendMessage(config: _config, input: text);
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _connectionState = _ConnectionState.connected;
        _messages.add(
          ChatMessage(
            id: 'b_${DateTime.now().microsecondsSinceEpoch}',
            text: result.response,
            sender: MessageSender.bot,
            createdAt: DateTime.now(),
            serverTimestamp: result.timestamp,
          ),
        );
      });
    } on AbotException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        if (e.statusCode == null) {
          _connectionState = _ConnectionState.offline;
        }
        _messages.add(
          ChatMessage(
            id: 'e_${DateTime.now().microsecondsSinceEpoch}',
            text: e.message,
            sender: MessageSender.error,
            createdAt: DateTime.now(),
            failedInput: text,
          ),
        );
      });
    }

    _scrollToBottom();
    if (mounted) {
      _inputFocusNode.requestFocus();
    }
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SettingsSheet(
        isConnected: _connectionState != _ConnectionState.offline,
        isDarkMode: widget.isDarkMode,
        showQuickBar: _showQuickBar,
        hasMessages: _messages.isNotEmpty,
        onCheckConnection: _verifyConnection,
        onToggleTheme: widget.onToggleTheme,
        onToggleQuickBar: () => setState(() => _showQuickBar = !_showQuickBar),
        onClearChat: _clearChat,
      ),
    );
  }

  void _clearChat() {
    if (_messages.isEmpty) return;
    setState(() {
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: _buildAppBar(theme, isDark),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF0A0A0A), Color(0xFF121212)]
                : const [Color(0xFFF4FAF6), Color(0xFFE7F3EC)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                children: [
                  Expanded(
                    child: _messages.isEmpty
                        ? WelcomeHero(
                            onSelectPrompt: (prompt) => _sendPrompt(prompt),
                            isConnected:
                                _connectionState != _ConnectionState.offline,
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                            itemCount: _messages.length + (_isSending ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _messages.length) {
                                return const TypingIndicator();
                              }
                              final msg = _messages[index];
                              return ChatBubble(
                                key: ValueKey(msg.id),
                                message: msg,
                                onRetry: msg.failedInput != null
                                    ? () => _sendPrompt(msg.failedInput)
                                    : null,
                              );
                            },
                          ),
                  ),
                  if (_showQuickBar)
                    _buildQuickPromptStrip(theme, isDark),
                  _buildComposer(theme, isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme, bool isDark) {
    final Color statusColor;
    final String statusLabel;

    switch (_connectionState) {
      case _ConnectionState.connected:
        statusColor = const Color(0xFF10B981);
        statusLabel = 'Terhubung';
      case _ConnectionState.checking:
        statusColor = const Color(0xFFF59E0B);
        statusLabel = 'Memeriksa...';
      case _ConnectionState.offline:
        statusColor = const Color(0xFFF43F5E);
        statusLabel = 'Offline';
    }

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: isDark
          ? const Color(0xFF111111)
          : Colors.white.withValues(alpha: 0.92),
      titleSpacing: 16,
      title: Row(
        children: [
          EcoBotLogo(
            size: 38,
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Echo Bot Assistant',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              InkWell(
                onTap: _openSettings,
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Tombol Pertanyaan Cepat',
          onPressed: () => setState(() => _showQuickBar = !_showQuickBar),
          icon: Icon(
            _showQuickBar
                ? Icons.tips_and_updates_rounded
                : Icons.tips_and_updates_outlined,
            color: _showQuickBar ? theme.colorScheme.primary : null,
          ),
        ),
        IconButton(
          tooltip: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
          onPressed: widget.onToggleTheme,
          icon: Icon(
            widget.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
          ),
        ),
        if (_messages.isNotEmpty)
          IconButton(
            tooltip: 'Bersihkan Chat',
            onPressed: _clearChat,
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        IconButton(
          tooltip: 'Info & Preferensi',
          onPressed: _openSettings,
          icon: const Icon(Icons.info_outline_rounded),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildQuickPromptStrip(ThemeData theme, bool isDark) {
    const prompts = composerQuickPrompts;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: SizedBox(
        height: 44,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: prompts.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final item = prompts[index];
            return ActionChip(
              avatar: Icon(item.icon, size: 16, color: theme.colorScheme.primary),
              label: Text(item.prompt, style: const TextStyle(fontSize: 12.5)),
              backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              side: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.08),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onPressed: _isSending ? null : () => _sendPrompt(item.prompt),
            );
          },
        ),
      ),
    );
  }

  Widget _buildComposer(ThemeData theme, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                focusNode: _inputFocusNode,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendPrompt(),
                onChanged: (_) => setState(() {}),
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tulis pertanyaan untuk Echo Bot...',
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _textController,
                builder: (context, value, _) {
                  final canSend = value.text.trim().isNotEmpty && !_isSending;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: canSend
                          ? LinearGradient(
                              colors: isDark
                                  ? const [Color(0xFFF5F5F5), Color(0xFFD4D4D4)]
                                  : const [
                                      Color(0xFF1B4332),
                                      Color(0xFF2D6A4F),
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: canSend
                          ? null
                          : theme.colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                    child: IconButton(
                      tooltip: 'Kirim Pesan',
                      onPressed: canSend ? () => _sendPrompt() : null,
                      icon: _isSending
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.arrow_upward_rounded,
                              color: canSend
                                  ? (isDark
                                        ? const Color(0xFF111111)
                                        : Colors.white)
                                  : theme.colorScheme.onSurface.withValues(
                                      alpha: 0.4,
                                    ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
