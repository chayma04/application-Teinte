import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teinte/core/errors/app_exception.dart';
import 'package:teinte/data/models/chat_message.dart';
import 'package:teinte/data/models/chat_session.dart';

/// Firestore CRUD for chat sessions and messages.
///
/// Stored as two flat collections: `chat_sessions` and `chat_messages`.
class ChatRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Create a new chat session
  Future<ChatSession> createSession({
    required String userId,
    String title = 'New Conversation',
  }) async {
    try {
      final now = DateTime.now();
      final doc = _db.collection('chat_sessions').doc();
      final session = ChatSession(
        id: doc.id,
        userId: userId,
        title: title,
        createdAt: now,
        updatedAt: now,
      );
      await doc.set(session.toJson());
      return session;
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to create chat session',
        originalError: e,
      );
    }
  }

  /// Get all sessions for a user, most recent first
  Future<List<ChatSession>> getSessions(String userId) async {
    try {
      final snapshot = await _db
          .collection('chat_sessions')
          .where('user_id', isEqualTo: userId)
          .orderBy('updated_at', descending: true)
          .limit(50)
          .get();
      return snapshot.docs
          .map((doc) => ChatSession.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to load chat sessions',
        originalError: e,
      );
    }
  }

  /// Get a single session by ID (null if it doesn't exist)
  Future<ChatSession?> getSession(String sessionId) async {
    try {
      final doc = await _db.collection('chat_sessions').doc(sessionId).get();
      if (!doc.exists) return null;
      return ChatSession.fromJson(doc.data()!);
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to load chat session',
        originalError: e,
      );
    }
  }

  /// Get messages for a session (most recent 200, in chronological order)
  Future<List<ChatMessage>> getMessages(String sessionId) async {
    try {
      final snapshot = await _db
          .collection('chat_messages')
          .where('session_id', isEqualTo: sessionId)
          .orderBy('created_at', descending: true)
          .limit(200)
          .get();
      return snapshot.docs.reversed
          .map((doc) => ChatMessage.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to load messages',
        originalError: e,
      );
    }
  }

  /// Save a message and bump the session's updated_at atomically
  Future<ChatMessage> saveMessage(ChatMessage message) async {
    try {
      final batch = _db.batch();
      batch.set(
        _db.collection('chat_messages').doc(message.id),
        message.toJson(),
      );
      batch.update(
        _db.collection('chat_sessions').doc(message.sessionId),
        {'updated_at': Timestamp.fromDate(DateTime.now())},
      );
      await batch.commit();
      return message;
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to save message',
        originalError: e,
      );
    }
  }

  /// Delete a session and its messages
  Future<void> deleteSession(String sessionId) async {
    try {
      final messages = await _db
          .collection('chat_messages')
          .where('session_id', isEqualTo: sessionId)
          .get();
      final batch = _db.batch();
      for (final doc in messages.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_db.collection('chat_sessions').doc(sessionId));
      await batch.commit();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to delete session',
        originalError: e,
      );
    }
  }
}
