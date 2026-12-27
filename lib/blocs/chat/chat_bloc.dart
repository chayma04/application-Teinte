import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/chat_message.dart';
import 'package:teinte/data/models/chat_session.dart';
import 'package:teinte/data/models/user_profile.dart';
import 'package:teinte/data/repositories/chat_repository.dart';
import 'package:teinte/data/services/groq_chat_service.dart';
import 'package:uuid/uuid.dart';

// ─── Events ───

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => [];
}

class ChatStartSession extends ChatEvent {
  final String userId;
  final AnalysisResult? lastAnalysis;
  final UserProfile? profile;

  const ChatStartSession({
    required this.userId,
    this.lastAnalysis,
    this.profile,
  });

  @override
  List<Object?> get props => [userId, lastAnalysis, profile];
}

class ChatSendMessage extends ChatEvent {
  final String content;

  const ChatSendMessage({required this.content});

  @override
  List<Object?> get props => [content];
}

class ChatLoadHistory extends ChatEvent {
  final String sessionId;

  const ChatLoadHistory({required this.sessionId});

  @override
  List<Object?> get props => [sessionId];
}

class ChatClearSession extends ChatEvent {
  const ChatClearSession();
}

// ─── States ───

abstract class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  const ChatLoading();
}

class ChatReady extends ChatState {
  final ChatSession session;
  final List<ChatMessage> messages;
  final bool isTyping;

  const ChatReady({
    required this.session,
    required this.messages,
    this.isTyping = false,
  });

  @override
  List<Object?> get props => [session, messages, isTyping];

  ChatReady copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
  }) {
    return ChatReady(
      session: session,
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}

// ─── Bloc ───

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;
  final GroqChatService _groqChatService;

  String? _userId;
  AnalysisResult? _lastAnalysis;
  UserProfile? _profile;

  ChatBloc({
    required ChatRepository chatRepository,
    required GroqChatService groqChatService,
  })  : _chatRepository = chatRepository,
        _groqChatService = groqChatService,
        super(const ChatInitial()) {
    on<ChatStartSession>(_onStartSession);
    on<ChatSendMessage>(_onSendMessage);
    on<ChatLoadHistory>(_onLoadHistory);
    on<ChatClearSession>(_onClearSession);
  }

  Future<void> _onStartSession(
    ChatStartSession event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());
    _userId = event.userId;
    _lastAnalysis = event.lastAnalysis;
    _profile = event.profile;

    try {
      final session = await _chatRepository.createSession(
        userId: event.userId,
        title: _lastAnalysis != null
            ? '${_lastAnalysis!.season} analysis'
            : 'Style chat',
      );
      emit(ChatReady(
        session: session,
        messages: const [],
      ));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onSendMessage(
    ChatSendMessage event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatReady) return;

    // Add user message optimistically
    final userMessage = ChatMessage(
      id: const Uuid().v4(),
      sessionId: currentState.session.id,
      userId: _userId ?? '',
      role: 'user',
      content: event.content,
      timestamp: DateTime.now(),
    );

    final updatedMessages = [...currentState.messages, userMessage];
    emit(currentState.copyWith(messages: updatedMessages, isTyping: true));

    // Persist the user message in the background while Groq responds
    unawaited(
      _chatRepository
          .saveMessage(userMessage)
          .catchError((Object _) => userMessage),
    );

    // Build history for Groq context (last 10 messages max to save tokens)
    final previousMessages = updatedMessages
        .where((m) => m.id != userMessage.id)
        .toList();
    final recentHistory = previousMessages
        .skip(previousMessages.length > 10 ? previousMessages.length - 10 : 0)
        .map((m) => {'role': m.role, 'content': m.content})
        .toList();

    // Call Groq
    try {
      final response = await _groqChatService.sendMessage(
        userMessage: event.content,
        history: recentHistory,
        lastAnalysis: _lastAnalysis,
        profile: _profile,
      );

      final assistantMessage = ChatMessage(
        id: const Uuid().v4(),
        sessionId: currentState.session.id,
        userId: _userId ?? '',
        role: 'assistant',
        content: response,
        timestamp: DateTime.now(),
      );

      emit(currentState.copyWith(
        messages: [...updatedMessages, assistantMessage],
        isTyping: false,
      ));
      unawaited(
        _chatRepository
            .saveMessage(assistantMessage)
            .catchError((Object _) => assistantMessage),
      );
    } catch (e) {
      // Even on error, show the user message and a fallback
      final fallback = ChatMessage(
        id: const Uuid().v4(),
        sessionId: currentState.session.id,
        userId: _userId ?? '',
        role: 'assistant',
        content:
            'Sorry, I had trouble connecting. Please try again in a moment.',
        timestamp: DateTime.now(),
      );
      emit(currentState.copyWith(
        messages: [...updatedMessages, fallback],
        isTyping: false,
      ));
    }
  }

  Future<void> _onLoadHistory(
    ChatLoadHistory event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());
    try {
      final session = await _chatRepository.getSession(event.sessionId);
      if (session == null) {
        emit(const ChatError('Chat session not found.'));
        return;
      }
      final messages = await _chatRepository.getMessages(event.sessionId);
      emit(ChatReady(session: session, messages: messages));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  void _onClearSession(
    ChatClearSession event,
    Emitter<ChatState> emit,
  ) {
    _lastAnalysis = null;
    _profile = null;
    emit(const ChatInitial());
  }
}
