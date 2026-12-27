import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:teinte/blocs/analysis/analysis_bloc.dart';
import 'package:teinte/blocs/auth/auth_bloc.dart';
import 'package:teinte/blocs/chat/chat_bloc.dart';
import 'package:teinte/data/repositories/chat_repository.dart';
import 'package:teinte/data/services/groq_chat_service.dart';
import 'package:teinte/presentation/screens/chat/widgets/chat_bubble.dart';
import 'package:teinte/presentation/screens/chat/widgets/quick_prompt_chip.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatBloc _chatBloc;

  static const _quickPrompts = [
    'What colors should I wear to a wedding?',
    'Help me pick interview outfit colors',
    'Which jewelry metals suit me?',
    'What colors should I avoid?',
    'Best colors for a date night?',
    'Suggest a casual weekend palette',
  ];

  @override
  void initState() {
    super.initState();
    _chatBloc = ChatBloc(
      chatRepository: context.read<ChatRepository>(),
      groqChatService: context.read<GroqChatService>(),
    );
    _startSession();
  }

  void _startSession() {
    final authState = context.read<AuthBloc>().state;
    final analysisState = context.read<AnalysisBloc>().state;
    if (authState is Authenticated) {
      _chatBloc.add(ChatStartSession(
        userId: authState.profile.uid,
        profile: authState.profile,
        lastAnalysis: analysisState is AnalysisComplete
            ? analysisState.result
            : null,
      ));
    }
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    _chatBloc.add(ChatSendMessage(content: text.trim()));
    _controller.clear();
    // Scroll down after a short delay to allow the new bubble to render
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

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _chatBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _chatBloc,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFBEFEF),
                Color(0xFFFFE2E2),
                Color(0xFFF5CBCB),
                Color(0xFFC5B3D3),
              ],
              stops: [0.0, 0.33, 0.66, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(child: _buildChatArea()),
                _buildInputBar(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              onPressed: () => context.go('/analysis'),
            ),
            const Expanded(
              child: Text(
                'Teinte Assistant',
                style: TextStyle(
                  fontFamily: 'Playfair Display',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D2D2D),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_comment_outlined, size: 22),
              onPressed: _startSession,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatArea() {
    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is ChatReady && state.messages.isNotEmpty) {
          _scrollToBottom();
        }
      },
      builder: (context, state) {
        if (state is ChatLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFC5B3D3),
            ),
          );
        }

        if (state is ChatError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      color: Color(0xFF8B7B8B), size: 48),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF5C4F5C),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _retryButton(),
                ],
              ),
            ),
          );
        }

        if (state is ChatReady) {
          final messages = state.messages;
          return Column(
            children: [
              if (messages.isEmpty) _buildQuickPrompts(),
              Expanded(
                child: messages.isEmpty
                    ? _buildWelcomeBody()
                    : _buildMessageList(state),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildWelcomeBody() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          'Ask me anything about colors, outfits,\njewelry, or skin-tone advice.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: Color(0xFF8B7B8B),
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickPrompts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _quickPrompts.map((prompt) {
          return QuickPromptChip(
            label: prompt,
            onTap: () => _send(prompt),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMessageList(ChatReady state) {
    final items = state.messages;
    final showTyping = state.isTyping;
    final itemCount = items.length + (showTyping ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (showTyping && index == items.length) {
          return _buildTypingIndicator();
        }
        return ChatBubble(message: items[index]);
      },
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const SizedBox(
          width: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Dot(delay: 0),
              _Dot(delay: 200),
              _Dot(delay: 400),
            ],
          ),
        ),
      ),
    );
  }

  Widget _retryButton() {
    return TextButton(
      onPressed: _startSession,
      style: TextButton.styleFrom(
        backgroundColor: const Color(0xFFFBEFEF),
        foregroundColor: const Color(0xFF5C4F5C),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      child: const Text('Try again'),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEFEF).withValues(alpha: 0.92),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.5), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ask about colors, outfits, jewelry...',
                  hintStyle: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0xFFB0A0B0),
                  ),
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: Color(0xFF2D2D2D),
                ),
                maxLines: null,
                onSubmitted: _send,
              ),
            ),
          ),
          const SizedBox(width: 10),
          BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              final canSend = state is ChatReady && !state.isTyping;
              return GestureDetector(
                onTap: canSend ? () => _send(_controller.text) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: canSend
                        ? const LinearGradient(
                      colors: [
                        Color(0xFFF5CBCB),
                        Color(0xFFC5B3D3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : LinearGradient(
                      colors: [
                        const Color(0xFFF5CBCB).withValues(alpha: 0.4),
                        const Color(0xFFC5B3D3).withValues(alpha: 0.4),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: canSend
                        ? [
                      BoxShadow(
                        color: const Color(0xFFC5B3D3).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                        : [],
                  ),
                  child: const Icon(
                    Icons.arrow_upward,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: child,
        );
      },
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Color(0xFFC5B3D3),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}