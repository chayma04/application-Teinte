import 'dart:io';
import 'dart:math';
import 'package:image/image.dart' as img;
import 'package:teinte/core/theme/color_palette.dart';
import 'package:teinte/core/utils/color_utils.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/wardrobe_item.dart';
import 'package:uuid/uuid.dart';

class WardrobeService {
  /// Extract dominant color from a clothing image and match against the
  /// user's palette. Returns a [WardrobeItem] with match rating.
  Future<WardrobeItem> analyzeAndMatch({
    required String imagePath,
    required String label,
    required AnalysisResult userResult,
  }) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw Exception('Could not decode image');
    }

    // Keep the central 60% to limit the background, then resize
    final upright = img.bakeOrientation(image);
    final center = img.copyCrop(
      upright,
      x: (upright.width * 0.2).round(),
      y: (upright.height * 0.2).round(),
      width: (upright.width * 0.6).round(),
      height: (upright.height * 0.6).round(),
    );
    final resized = img.copyResize(center, width: 150);
    final labPixels = <List<double>>[];

    // Sample every pixel and convert to LAB
    for (var y = 0; y < resized.height; y++) {
      for (var x = 0; x < resized.width; x++) {
        final pixel = resized.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();
        labPixels.add(ColorUtils.rgbToLab(r, g, b));
      }
    }

    // K-means to find dominant color clusters
    final clusters = ColorUtils.kMeansLab(labPixels, k: 3, maxIterations: 10);
    if (clusters.isEmpty) {
      throw Exception('No color data extracted');
    }

    // Pick the largest cluster as dominant
    final dominant = clusters.reduce((a, b) => a.count > b.count ? a : b);

    // Convert dominant LAB back to hex
    final dominantHex = _labToHex(dominant.l, dominant.a, dominant.b);

    // Find closest match in user's recommended palette
    final userLabColors = userResult.recommendedColors
        .map((name) => ColorPalette.colorToLab(ColorPalette.fromName(name)))
        .toList();

    double minDeltaE = double.infinity;
    for (final lab in userLabColors) {
      final d = ColorUtils.labDistance(dominant.centroid, lab);
      if (d < minDeltaE) minDeltaE = d;
    }

    // Also check avoid colors — if close to an avoid, downgrade
    double minAvoidDeltaE = double.infinity;
    for (final name in userResult.avoidColors) {
      final lab = ColorPalette.colorToLab(ColorPalette.fromName(name));
      final d = ColorUtils.labDistance(dominant.centroid, lab);
      if (d < minAvoidDeltaE) minAvoidDeltaE = d;
    }

    final rating = _classify(minDeltaE, minAvoidDeltaE);

    return WardrobeItem(
      id: const Uuid().v4(),
      label: label,
      dominantColorHex: dominantHex,
      matchRating: rating,
      deltaE: minDeltaE,
      createdAt: DateTime.now(),
    );
  }

  /// Classify match quality based on Delta-E distances.
  ///
  /// Delta-E thresholds (CIE76):
  ///   < 5  → imperceptible difference (great match)
  ///   5–15 → noticeable but acceptable (okay)
  ///   > 15 → clearly different (avoid / clashing)
  ///
  /// If the color is also close to an avoid color (Delta-E < 12),
  /// downgrade by one tier.
  String _classify(double deltaE, double avoidDeltaE) {
    String base;
    if (deltaE < 8) {
      base = 'great';
    } else if (deltaE < 18) {
      base = 'okay';
    } else {
      base = 'avoid';
    }

    // If also close to an avoid color, downgrade
    if (avoidDeltaE < 12 && base == 'great') {
      base = 'okay';
    } else if (avoidDeltaE < 12 && base == 'okay') {
      base = 'avoid';
    }

    return base;
  }

  /// Convert LAB values back to a hex string (approximate, via inverse sRGB)
  String _labToHex(double l, double a, double bLab) {
    // LAB → XYZ
    final y = (l + 16) / 116;
    final x = a / 500 + y;
    final z = y - bLab / 200;

    const epsilon = 0.008856;
    const kappa = 903.3;

    final xn = x > epsilon ? x * x * x : (116 * x - 16) / kappa;
    final yn = l > kappa * epsilon ? y * y * y : l / kappa;
    final zn = z > epsilon ? z * z * z : (116 * z - 16) / kappa;

    // D65 white point
    final xr = (xn * 0.95047).clamp(0.0, 1.0);
    final yr = yn.clamp(0.0, 1.0);
    final zr = (zn * 1.08883).clamp(0.0, 1.0);

    // XYZ → linear sRGB
    double rl = xr * 3.2406 + yr * -1.5372 + zr * -0.4986;
    double gl = xr * -0.9689 + yr * 1.8758 + zr * 0.0415;
    double bl = xr * 0.0557 + yr * -0.2040 + zr * 1.0570;

    rl = rl.clamp(0.0, 1.0);
    gl = gl.clamp(0.0, 1.0);
    bl = bl.clamp(0.0, 1.0);

    // Linear → sRGB
    int r = ((rl <= 0.0031308
        ? rl * 12.92
        : 1.055 * pow(rl, 1 / 2.4) - 0.055) *
        255)
        .clamp(0, 255)
        .round();
    int g = ((gl <= 0.0031308
        ? gl * 12.92
        : 1.055 * pow(gl, 1 / 2.4) - 0.055) *
        255)
        .clamp(0, 255)
        .round();
    int bv = ((bl <= 0.0031308
        ? bl * 12.92
        : 1.055 * pow(bl, 1 / 2.4) - 0.055) *
        255)
        .clamp(0, 255)
        .round();

    return '#${r.toRadixString(16).padLeft(2, '0')}'
        '${g.toRadixString(16).padLeft(2, '0')}'
        '${bv.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }
}