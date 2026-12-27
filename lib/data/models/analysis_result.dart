import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class AnalysisResult extends Equatable {
  final String id;
  final String userId;
  final DateTime timestamp;
  final String undertone;
  final String depth;
  final String season;
  final List<String> skinFlags;
  final List<String> recommendedColors;
  final List<String> avoidColors;
  final String adviceText;
  final String? styleNotes;
  final Map<String, dynamic>? jewelryRecommendations;

  const AnalysisResult({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.undertone,
    required this.depth,
    required this.season,
    required this.skinFlags,
    required this.recommendedColors,
    required this.avoidColors,
    required this.adviceText,
    this.styleNotes,
    this.jewelryRecommendations,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      undertone: json['undertone'] as String,
      depth: json['depth'] as String,
      season: json['season'] as String,
      skinFlags: List<String>.from(json['skin_flags'] as List),
      recommendedColors: List<String>.from(json['recommended_colors'] as List),
      avoidColors: List<String>.from(json['avoid_colors'] as List),
      adviceText: json['advice_text'] as String,
      styleNotes: json['style_notes'] as String?,
      jewelryRecommendations: json['jewelry_recommendations'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'timestamp': Timestamp.fromDate(timestamp),
        'undertone': undertone,
        'depth': depth,
        'season': season,
        'skin_flags': skinFlags,
        'recommended_colors': recommendedColors,
        'avoid_colors': avoidColors,
        'advice_text': adviceText,
        'style_notes': styleNotes,
        'jewelry_recommendations': jewelryRecommendations,
      };

  @override
  List<Object?> get props => [id, userId, timestamp];
}
