import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String id;
  final String sessionId;
  final String userId;
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.sessionId,
    required this.userId,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      userId: json['user_id'] as String? ?? '',
      role: json['role'] as String,
      content: json['content'] as String,
      timestamp: (json['created_at'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'session_id': sessionId,
        'user_id': userId,
        'role': role,
        'content': content,
        'created_at': Timestamp.fromDate(timestamp),
      };

  ChatMessage copyWith({String? content}) {
    return ChatMessage(
      id: id,
      sessionId: sessionId,
      userId: userId,
      role: role,
      content: content ?? this.content,
      timestamp: timestamp,
    );
  }

  @override
  List<Object?> get props => [id, sessionId, userId, role, content, timestamp];
}
