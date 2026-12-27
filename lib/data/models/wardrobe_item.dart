import 'package:equatable/equatable.dart';

class WardrobeItem extends Equatable {
  final String id;
  final String label;
  final String dominantColorHex;
  final String matchRating; // "great" | "okay" | "avoid"
  final double deltaE;
  final DateTime createdAt;

  const WardrobeItem({
    required this.id,
    required this.label,
    required this.dominantColorHex,
    required this.matchRating,
    required this.deltaE,
    required this.createdAt,
  });

  WardrobeItem copyWith({
    String? label,
    String? matchRating,
  }) {
    return WardrobeItem(
      id: id,
      label: label ?? this.label,
      dominantColorHex: dominantColorHex,
      matchRating: matchRating ?? this.matchRating,
      deltaE: deltaE,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'dominantColorHex': dominantColorHex,
    'matchRating': matchRating,
    'deltaE': deltaE,
    'createdAt': createdAt.toIso8601String(),
  };

  factory WardrobeItem.fromJson(Map<String, dynamic> json) {
    return WardrobeItem(
      id: json['id'] as String,
      label: json['label'] as String,
      dominantColorHex: json['dominantColorHex'] as String,
      matchRating: json['matchRating'] as String,
      deltaE: (json['deltaE'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props =>
      [id, label, dominantColorHex, matchRating, deltaE, createdAt];
}