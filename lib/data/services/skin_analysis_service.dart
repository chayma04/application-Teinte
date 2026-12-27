import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:teinte/core/utils/color_utils.dart';
import 'package:teinte/data/models/skin_tone_result.dart';
import 'package:teinte/data/services/face_detection_service.dart';

class SkinAnalysisService {
  /// Extract skin tone from image pixels using face regions
  SkinToneResult analyzeSkinTone({
    required Uint8List imageBytes,
    required int imageWidth,
    required int imageHeight,
    required List<SkinRegion> skinRegions,
  }) {
    // imageBytes is a compressed file (JPEG/PNG): decode it first.
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw Exception('Could not decode image');
    }
    // Apply EXIF rotation so pixels match ML Kit face coordinates.
    final image = img.bakeOrientation(decoded);

    final labPixels = <List<double>>[];

    for (final region in skinRegions) {
      final pixels = _sampleRegionPixels(
        image: image,
        centerX: region.centerX,
        centerY: region.centerY,
        radius: region.radius,
      );
      labPixels.addAll(pixels);
    }

    if (labPixels.isEmpty) {
      // Fallback to default
      return const SkinToneResult(
        undertone: Undertone.neutral,
        depth: SkinDepth.medium,
        season: Season.summer,
        dominantL: 55,
        dominantA: 15,
        dominantB: 15,
      );
    }

    // K-means clustering on LAB pixels
    final clusters = ColorUtils.kMeansLab(
      labPixels,
      k: 5,
      maxIterations: 20,
    );

    // Find the largest skin-like cluster
    final skinClusters = clusters.where((c) => c.isLikelySkin).toList();
    if (skinClusters.isEmpty) {
      // Use the largest cluster
      final largest = clusters.reduce((a, b) => a.count > b.count ? a : b);
      return _buildResult(largest.l, largest.a, largest.b);
    }

    // Weight by count (most pixels = most representative)
    double totalWeight = 0;
    double weightedL = 0;
    double weightedA = 0;
    double weightedB = 0;

    for (final cluster in skinClusters) {
      final weight = cluster.count.toDouble();
      weightedL += cluster.l * weight;
      weightedA += cluster.a * weight;
      weightedB += cluster.b * weight;
      totalWeight += weight;
    }

    return _buildResult(
      weightedL / totalWeight,
      weightedA / totalWeight,
      weightedB / totalWeight,
    );
  }

  SkinToneResult _buildResult(double l, double a, double b) {
    final undertone = ColorUtils.determineUndertone(l, a, b);
    final depth = ColorUtils.determineDepth(l);

    return SkinToneResult.fromAnalysis(
      undertone: undertone == 'warm'
          ? Undertone.warm
          : undertone == 'cool'
          ? Undertone.cool
          : Undertone.neutral,
      depth: _parseDepth(depth),
      l: l,
      a: a,
      b: b,
    );
  }

  SkinDepth _parseDepth(String depth) {
    switch (depth) {
      case 'fair':
        return SkinDepth.fair;
      case 'light':
        return SkinDepth.light;
      case 'medium':
        return SkinDepth.medium;
      case 'tan':
        return SkinDepth.tan;
      case 'deep':
        return SkinDepth.deep;
      default:
        return SkinDepth.medium;
    }
  }


  List<List<double>> _sampleRegionPixels({
    required img.Image image,
    required int centerX,
    required int centerY,
    required int radius,
  }) {
    final pixels = <List<double>>[];


    final x1 = (centerX - radius).clamp(0, image.width - 1);
    final y1 = (centerY - radius).clamp(0, image.height - 1);
    final x2 = (centerX + radius).clamp(0, image.width - 1);
    final y2 = (centerY + radius).clamp(0, image.height - 1);

    for (var y = y1; y <= y2; y += 2) {
      for (var x = x1; x <= x2; x += 2) {
        // Check if within circle
        final dx = x - centerX;
        final dy = y - centerY;
        if (dx * dx + dy * dy > radius * radius) continue;

        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();


        final lab = ColorUtils.rgbToLab(r, g, b);
        pixels.add(lab);
      }
    }

    return pixels;
  }
}