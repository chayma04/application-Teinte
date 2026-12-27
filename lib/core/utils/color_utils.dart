import 'dart:math';

class ColorUtils {
  ColorUtils._();

  /// Convert RGB (0-255) to CIE LAB
  /// LAB is perceptually uniform — better for skin tone clustering
  static List<double> rgbToLab(int r, int g, int b) {
    // Normalize
    double rn = r / 255.0;
    double gn = g / 255.0;
    double bn = b / 255.0;

    // sRGB to linear
    rn = rn > 0.04045 ? pow((rn + 0.055) / 1.055, 2.4).toDouble() : rn / 12.92;
    gn = gn > 0.04045 ? pow((gn + 0.055) / 1.055, 2.4).toDouble() : gn / 12.92;
    bn = bn > 0.04045 ? pow((bn + 0.055) / 1.055, 2.4).toDouble() : bn / 12.92;

    // Linear RGB to XYZ (D65 illuminant)
    double x = (rn * 0.4124564 + gn * 0.3575761 + bn * 0.1804375) / 0.95047;
    double y = (rn * 0.2126729 + gn * 0.7151522 + bn * 0.0721750) / 1.00000;
    double z = (rn * 0.0193339 + gn * 0.1191920 + bn * 0.9503041) / 1.08883;

    // XYZ to LAB
    const double epsilon = 0.008856;
    const double kappa = 903.3;

    x = x > epsilon ? pow(x, 1 / 3).toDouble() : (kappa * x + 16) / 116;
    y = y > epsilon ? pow(y, 1 / 3).toDouble() : (kappa * y + 16) / 116;
    z = z > epsilon ? pow(z, 1 / 3).toDouble() : (kappa * z + 16) / 116;

    final l = 116 * y - 16;
    final a = 500 * (x - y);
    final bLab = 200 * (y - z);

    return [l, a, bLab];
  }

  /// Convert RGB to HSV (Hue, Saturation, Value)
  static List<double> rgbToHsv(int r, int g, int b) {
    final rn = r / 255.0;
    final gn = g / 255.0;
    final bn = b / 255.0;

    final maxVal = [rn, gn, bn].reduce(max);
    final minVal = [rn, gn, bn].reduce(min);
    final delta = maxVal - minVal;

    double h = 0;
    double s = maxVal == 0 ? 0 : delta / maxVal;
    final v = maxVal;

    if (delta != 0) {
      if (maxVal == rn) {
        h = ((gn - bn) / delta) % 6;
      } else if (maxVal == gn) {
        h = (bn - rn) / delta + 2;
      } else {
        h = (rn - gn) / delta + 4;
      }
      h *= 60;
      if (h < 0) h += 360;
    }

    return [h, s, v];
  }

  /// Determine undertone from LAB values
  /// Positive b* axis: yellow (warm). Negative b*: blue (cool).
  /// The a* axis helps distinguish pink/olive undertones.
  static String determineUndertone(double l, double a, double b) {
    // b channel is the strongest warm/cool indicator
    // Positive = warm (yellow), Negative = cool (blue)
    if (b > 15) {
      return 'warm';
    } else if (b < -5) {
      return 'cool';
    } else {
      // Use a* as tiebreaker
      if (a > 10) return 'warm'; // more red/pink
      if (a < 5) return 'cool';  // more blue/pink
      return 'neutral';
    }
  }

  /// Map L* value to skin depth category
  static String determineDepth(double l) {
    if (l > 80) return 'fair';
    if (l > 70) return 'light';
    if (l > 55) return 'medium';
    if (l > 40) return 'tan';
    return 'deep';
  }

  /// Map undertone + depth to seasonal color category
  static String determineSeason(String undertone, String depth) {
    if (undertone == 'warm') {
      if (depth == 'fair' || depth == 'light') return 'spring';
      return 'autumn';
    } else if (undertone == 'cool') {
      if (depth == 'fair' || depth == 'light') return 'summer';
      return 'winter';
    } else {
      // Neutral — pick based on depth
      if (depth == 'fair' || depth == 'light') return 'spring';
      if (depth == 'medium') return 'summer';
      return 'autumn';
    }
  }

  /// Euclidean distance between two LAB colors
  static double labDistance(List<double> c1, List<double> c2) {
    return sqrt(
      pow(c1[0] - c2[0], 2) +
      pow(c1[1] - c2[1], 2) +
      pow(c1[2] - c2[2], 2),
    );
  }

  /// Simple K-means clustering on LAB pixels
  /// Returns cluster centroids and their pixel counts
  static List<LabCluster> kMeansLab(
    List<List<double>> labPixels, {
    int k = 5,
    int maxIterations = 20,
  }) {
    if (labPixels.isEmpty) return [];
    if (labPixels.length < k) {
      return labPixels
          .map((p) => LabCluster(centroid: p, count: 1))
          .toList();
    }

    // Initialize centroids randomly from existing pixels
    final random = Random(42);
    List<List<double>> centroids = List.generate(
      k,
      (_) => labPixels[random.nextInt(labPixels.length)].toList(),
    );

    for (var iter = 0; iter < maxIterations; iter++) {
      // Assign pixels to nearest centroid
      final assignments = labPixels.map((pixel) {
        int bestIdx = 0;
        double bestDist = double.infinity;
        for (var i = 0; i < k; i++) {
          final d = labDistance(pixel, centroids[i]);
          if (d < bestDist) {
            bestDist = d;
            bestIdx = i;
          }
        }
        return bestIdx;
      }).toList();

      // Update centroids
      final newCentroids = List.generate(k, (i) {
        final assignedPixels = <List<double>>[];
        for (var j = 0; j < labPixels.length; j++) {
          if (assignments[j] == i) {
            assignedPixels.add(labPixels[j]);
          }
        }
        if (assignedPixels.isEmpty) return centroids[i];

        final avgL = assignedPixels.map((p) => p[0]).reduce((a, b) => a + b) /
            assignedPixels.length;
        final avgA = assignedPixels.map((p) => p[1]).reduce((a, b) => a + b) /
            assignedPixels.length;
        final avgB = assignedPixels.map((p) => p[2]).reduce((a, b) => a + b) /
            assignedPixels.length;
        return [avgL, avgA, avgB];
      });

      // Check convergence
      bool converged = true;
      for (var i = 0; i < k; i++) {
        if (labDistance(centroids[i], newCentroids[i]) > 0.5) {
          converged = false;
          break;
        }
      }
      centroids = newCentroids;
      if (converged) break;
    }

    // Count pixels per cluster
    final counts = List.filled(k, 0);
    for (final pixel in labPixels) {
      int bestIdx = 0;
      double bestDist = double.infinity;
      for (var i = 0; i < k; i++) {
        final d = labDistance(pixel, centroids[i]);
        if (d < bestDist) {
          bestDist = d;
          bestIdx = i;
        }
      }
      counts[bestIdx]++;
    }

    return List.generate(
      k,
      (i) => LabCluster(centroid: centroids[i], count: counts[i]),
    );
  }
}

class LabCluster {
  final List<double> centroid;
  final int count;

  const LabCluster({required this.centroid, required this.count});

  double get l => centroid[0];
  double get a => centroid[1];
  double get b => centroid[2];

  /// Is this cluster likely skin? (L: 30-85, a: 8-30, b: 8-30 for skin tones)
  bool get isLikelySkin =>
      l >= 30 && l <= 85 && a >= 5 && a <= 35 && b >= 5 && b <= 35;
}
