import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:avatar_glow/avatar_glow.dart';
import '../providers/chat_provider.dart';
import '../services/voice_service.dart';
import '../models/chat_message.dart';
import '../utils/theme.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/voice_waveform.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final VoiceService _voiceService = VoiceService();
  bool _voiceInitialized = false;
  String _selectedLocale = 'en-US';

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    await _voiceService.initialize();
    setState(() => _voiceInitialized = true);
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();

    final chatProvider = context.read<ChatProvider>();
    final response = await chatProvider.sendMessage(text);
    _scrollToBottom();

    // Speak response
    if (_voiceInitialized && response.isNotEmpty) {
      await _voiceService.speak(response);
    }
  }

  Future<void> _toggleVoice() async {
    if (!_voiceInitialized) return;
    final chatProvider = context.read<ChatProvider>();

    if (_voiceService.isListening) {
      await _voiceService.stopListening();
    } else {
      chatProvider.setState(ChatState.listening);
      await _voiceService.startListening(
        locale: _selectedLocale,
        onResult: (text) async {
          chatProvider.setState(ChatState.thinking);
          final response = await chatProvider.sendMessage(text, isVoice: true);
          _scrollToBottom();
          if (response.isNotEmpty) {
            chatProvider.setState(ChatState.speaking);
            await _voiceService.speak(response, locale: _selectedLocale);
            chatProvider.setState(ChatState.idle);
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _voiceService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final messages = chatProvider.messages;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: JarvisGradients.bgGrad),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(chatProvider),

              // Chat messages
              Expanded(
                child: messages.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        physics: const BouncingScrollPhysics(),
                        itemCount: messages.length +
                            (chatProvider.isLoading ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == messages.length) {
                            return const _TypingIndicator();
                          }
                          return ChatBubble(message: messages[i]);
                        },
                      ),
              ),

              // Voice waveform
              if (_voiceService.isListening)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      const VoiceWaveform(),
                      const SizedBox(height: 8),
                      Text(
                        _voiceService.recognizedText.isEmpty
                            ? 'Listening...'
                            : _voiceService.recognizedText,
                        style: const TextStyle(
                          color: JarvisTheme.neonCyan,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

              // Status text
              if (chatProvider.state == ChatState.thinking)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'JARVIS is thinking...',
                    style: TextStyle(
                      color: JarvisTheme.neonBlue,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                ),

              // Input bar
              _buildInputBar(chatProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ChatProvider chatProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: JarvisTheme.neonBlue.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: JarvisTheme.bgCard,
              border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: JarvisTheme.neonBlue.withOpacity(0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'J',
                style: TextStyle(
                  color: JarvisTheme.neonCyan,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'JARVIS AI',
                  style: TextStyle(
                    color: JarvisTheme.neonCyan,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Your Personal AI Assistant',
                  style: TextStyle(
                    color: JarvisTheme.textDim,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Language selector
          PopupMenuButton<String>(
            icon: const Icon(Icons.language, color: JarvisTheme.neonBlue),
            color: JarvisTheme.bgCard,
            onSelected: (locale) => setState(() => _selectedLocale = locale),
            itemBuilder: (_) => _voiceService.supportedLocales.map((l) =>
              PopupMenuItem<String>(
                value: l['locale'],
                child: Text(
                  l['name']!,
                  style: TextStyle(
                    color: _selectedLocale == l['locale']
                        ? JarvisTheme.neonCyan
                        : JarvisTheme.textPrimary,
                  ),
                ),
              ),
            ).toList(),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: JarvisTheme.textDim),
            onPressed: () => _confirmClear(context, chatProvider),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, ChatProvider chatProvider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: JarvisTheme.bgCard,
        title: const Text('Clear Chat', style: TextStyle(color: JarvisTheme.textPrimary)),
        content: const Text(
          'Delete all chat history?',
          style: TextStyle(color: JarvisTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: JarvisTheme.textDim)),
          ),
          TextButton(
            onPressed: () {
              chatProvider.clearHistory();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: JarvisTheme.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.smart_toy_outlined,
            size: 64,
            color: JarvisTheme.neonBlue.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hello, I\'m JARVIS',
            style: TextStyle(
              color: JarvisTheme.neonCyan,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'How can I assist you today?',
            style: TextStyle(color: JarvisTheme.textDim, fontSize: 14),
          ),
          const SizedBox(height: 32),
          _buildSuggestionChips(),
        ],
      ),
    );
  }

  Widget _buildSuggestionChips() {
    final suggestions = [
      'What time is it?',
      'Open YouTube',
      'What\'s my battery?',
      'Tell me a joke',
      'Mujhe weather batao',
      'Open Calculator',
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: suggestions.map((s) => GestureDetector(
        onTap: () async {
          final chatProvider = context.read<ChatProvider>();
          final response = await chatProvider.sendMessage(s);
          _scrollToBottom();
          if (_voiceInitialized && response.isNotEmpty) {
            await _voiceService.speak(response);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: JarvisTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.3)),
          ),
          child: Text(
            s,
            style: const TextStyle(
              color: JarvisTheme.neonBlue,
              fontSize: 12,
            ),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildInputBar(ChatProvider chatProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: BoxDecoration(
        color: JarvisTheme.bgCard.withOpacity(0.8),
        border: Border(
          top: BorderSide(color: JarvisTheme.neonBlue.withOpacity(0.15)),
        ),
      ),
      child: Row(
        children: [
          // Text field
          Expanded(
            child: TextField(
              controller: _textController,
              style: const TextStyle(color: JarvisTheme.textPrimary, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: const TextStyle(color: JarvisTheme.textDim),
                filled: true,
                fillColor: JarvisTheme.bgDark,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: JarvisTheme.neonBlue.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: JarvisTheme.neonBlue),
                ),
              ),
              onSubmitted: (_) => _sendText(),
            ),
          ),

          const SizedBox(width: 8),

          // Send button
          GestureDetector(
            onTap: _sendText,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: JarvisTheme.neonBlue.withOpacity(0.2),
                border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.5)),
              ),
              child: const Icon(Icons.send, color: JarvisTheme.neonBlue, size: 20),
            ),
          ),

          const SizedBox(width: 8),

          // Voice button
          AnimatedBuilder(
            animation: AlwaysStoppedAnimation(0),
            builder: (_, __) => AvatarGlow(
              animate: _voiceService.isListening,
              glowColor: JarvisTheme.neonCyan,
              duration: const Duration(milliseconds: 1500),
              repeat: true,
              child: GestureDetector(
                onTap: _toggleVoice,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _voiceService.isListening
                        ? const LinearGradient(
                            colors: [JarvisTheme.neonBlue, JarvisTheme.neonCyan])
                        : null,
                    color: _voiceService.isListening
                        ? null
                        : JarvisTheme.bgCard,
                    border: Border.all(
                      color: _voiceService.isListening
                          ? JarvisTheme.neonCyan
                          : JarvisTheme.neonBlue.withOpacity(0.4),
                      width: 2,
                    ),
                    boxShadow: _voiceService.isListening
                        ? [
                            BoxShadow(
                              color: JarvisTheme.neonCyan.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    _voiceService.isListening ? Icons.stop : Icons.mic,
                    color: _voiceService.isListening
                        ? Colors.black
                        : JarvisTheme.neonBlue,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: JarvisTheme.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: JarvisTheme.neonBlue.withOpacity(0.3)),
            ),
            child: Row(
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) {
                    final value = ((_controller.value - i * 0.2) % 1.0);
                    final opacity = value < 0.5 ? value * 2 : (1 - value) * 2;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: JarvisTheme.neonBlue.withOpacity(opacity.clamp(0.2, 1.0)),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
