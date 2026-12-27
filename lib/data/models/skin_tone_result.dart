import 'package:equatable/equatable.dart';

enum SkinDepth { fair, light, medium, tan, deep }

enum Undertone { warm, cool, neutral }

enum Season { spring, summer, autumn, winter }

class SkinToneResult extends Equatable {
  final Undertone undertone;
  final SkinDepth depth;
  final Season season;
  final double dominantL;
  final double dominantA;
  final double dominantB;

  const SkinToneResult({
    required this.undertone,
    required this.depth,
    required this.season,
    required this.dominantL,
    required this.dominantA,
    required this.dominantB,
  });

  factory SkinToneResult.fromAnalysis({
    required Undertone undertone,
    required SkinDepth depth,
    required double l,
    required double a,
    required double b,
  }) {
    final season = _mapToSeason(undertone, depth);
    return SkinToneResult(
      undertone: undertone,
      depth: depth,
      season: season,
      dominantL: l,
      dominantA: a,
      dominantB: b,
    );
  }

  static Season _mapToSeason(Undertone undertone, SkinDepth depth) {
    if (undertone == Undertone.warm) {
      return (depth == SkinDepth.fair || depth == SkinDepth.light)
          ? Season.spring
          : Season.autumn;
    } else if (undertone == Undertone.cool) {
      return (depth == SkinDepth.fair || depth == SkinDepth.light)
          ? Season.summer
          : Season.winter;
    } else {
      if (depth == SkinDepth.fair || depth == SkinDepth.light) return Season.spring;
      if (depth == SkinDepth.medium) return Season.summer;
      return Season.autumn;
    }
  }

  factory SkinToneResult.fromJson(Map<String, dynamic> json) {
    return SkinToneResult(
      undertone: Undertone.values.byName(json['undertone'] as String),
      depth: SkinDepth.values.byName(json['depth'] as String),
      season: Season.values.byName(json['season'] as String),
      dominantL: (json['dominantL'] as num).toDouble(),
      dominantA: (json['dominantA'] as num).toDouble(),
      dominantB: (json['dominantB'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'undertone': undertone.name,
        'depth': depth.name,
        'season': season.name,
        'dominantL': dominantL,
        'dominantA': dominantA,
        'dominantB': dominantB,
      };

  @override
  List<Object?> get props => [undertone, depth, season];
}
