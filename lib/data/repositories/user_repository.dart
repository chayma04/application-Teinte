import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teinte/core/errors/app_exception.dart';
import 'package:teinte/data/models/user_profile.dart';

/// Firestore CRUD for user profiles.
///
/// Convention: all Firestore access for domain objects goes through a
/// repository. firebase_auth_service.dart handles only Auth SDK calls.
/// Profiles are stored as `users/{uid}` documents.
class UserRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Create or overwrite a user profile.
  Future<void> saveProfile(UserProfile profile) async {
    try {
      await _db
          .collection('users')
          .doc(profile.uid)
          .set(profile.toJson(), SetOptions(merge: true));
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to save profile',
        originalError: e,
      );
    }
  }

  /// Fetch a user profile by UID. Returns null if not found.
  Future<UserProfile?> getProfile(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserProfile.fromJson(doc.data()!);
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to load profile',
        originalError: e,
      );
    }
  }

  /// Update specific fields on a user profile.
  Future<void> updateProfile(UserProfile profile) async {
    try {
      await _db
          .collection('users')
          .doc(profile.uid)
          .update(profile.toJson());
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to update profile',
        originalError: e,
      );
    }
  }

  /// Delete a user profile.
  Future<void> deleteProfile(String uid) async {
    try {
      await _db.collection('users').doc(uid).delete();
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to delete profile',
        originalError: e,
      );
    }
  }
}
