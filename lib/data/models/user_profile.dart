import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final DateTime createdAt;
  final UserPreferences preferences;

  const UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    required this.createdAt,
    this.preferences = const UserPreferences(),
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String?,
      createdAt: (json['created_at'] as Timestamp).toDate(),
      preferences: UserPreferences.fromJson(
        json['preferences'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'display_name': displayName,
        'created_at': Timestamp.fromDate(createdAt),
        'preferences': preferences.toJson(),
      };

  UserProfile copyWith({
    String? displayName,
    UserPreferences? preferences,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt,
      preferences: preferences ?? this.preferences,
    );
  }

  @override
  List<Object?> get props => [uid, email, displayName, createdAt, preferences];
}

class UserPreferences extends Equatable {
  final String? stylePreference;
  final String? genderPresentation;

  const UserPreferences({
    this.stylePreference,
    this.genderPresentation,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      stylePreference: json['stylePreference'] as String?,
      genderPresentation: json['genderPresentation'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'stylePreference': stylePreference,
        'genderPresentation': genderPresentation,
      };

  UserPreferences copyWith({
    String? stylePreference,
    String? genderPresentation,
  }) {
    return UserPreferences(
      stylePreference: stylePreference ?? this.stylePreference,
      genderPresentation: genderPresentation ?? this.genderPresentation,
    );
  }

  @override
  List<Object?> get props => [stylePreference, genderPresentation];
}
