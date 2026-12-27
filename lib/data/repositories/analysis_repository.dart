import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teinte/core/errors/app_exception.dart';
import 'package:teinte/data/models/analysis_result.dart';

/// Firestore CRUD for skin analysis results, stored in the `analyses`
/// collection with documents keyed by the app-generated analysis ID.
class AnalysisRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Save a new analysis result
  Future<void> saveAnalysis(AnalysisResult result) async {
    try {
      await _db.collection('analyses').doc(result.id).set(result.toJson());
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to save analysis',
        originalError: e,
      );
    }
  }

  /// Get all analyses for a user
  Future<List<AnalysisResult>> getAnalyses(String userId) async {
    try {
      final snapshot = await _db
          .collection('analyses')
          .where('user_id', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => AnalysisResult.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to load analyses',
        originalError: e,
      );
    }
  }

  /// Get a single analysis by ID
  Future<AnalysisResult?> getAnalysis(String userId, String analysisId) async {
    try {
      final doc =
          await _db.collection('analyses').doc(analysisId).get();
      final data = doc.data();
      if (!doc.exists || data == null || data['user_id'] != userId) {
        return null;
      }
      return AnalysisResult.fromJson(data);
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to load analysis',
        originalError: e,
      );
    }
  }

  /// Delete an analysis
  Future<void> deleteAnalysis(String userId, String analysisId) async {
    try {
      await _db.collection('analyses').doc(analysisId).delete();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to delete analysis',
        originalError: e,
      );
    }
  }

  /// Delete all analyses for a user (for account deletion)
  Future<void> deleteAllAnalyses(String userId) async {
    try {
      final snapshot = await _db
          .collection('analyses')
          .where('user_id', isEqualTo: userId)
          .get();
      final batch = _db.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to delete analyses',
        originalError: e,
      );
    }
  }
}
