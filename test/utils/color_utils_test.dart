import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:teinte/core/utils/color_utils.dart';

void main() {
  group('ColorUtils.rgbToLab', () {
    test('pure black maps to low L, near-zero a/b', () {
      final lab = ColorUtils.rgbToLab(0, 0, 0);
      expect(lab[0], closeTo(0, 1)); // L ~ 0
      expect(lab[1], closeTo(0, 1)); // a ~ 0
      expect(lab[2], closeTo(0, 1)); // b ~ 0
    });

    test('pure white maps to L ~100', () {
      final lab = ColorUtils.rgbToLab(255, 255, 255);
      expect(lab[0], closeTo(100, 2));
    });

    test('pure red has positive a (red-green axis)', () {
      final lab = ColorUtils.rgbToLab(255, 0, 0);
      expect(lab[1], greaterThan(30)); // strong red component
    });

    test('pure blue has negative b (yellow-blue axis)', () {
      final lab = ColorUtils.rgbToLab(0, 0, 255);
      expect(lab[2], lessThan(-30)); // strong blue component
    });

    test('pure yellow has positive b', () {
      final lab = ColorUtils.rgbToLab(255, 255, 0);
      expect(lab[2], greaterThan(80));
    });
  });

  group('ColorUtils.rgbToHsv', () {
    test('pure red has hue 0', () {
      final hsv = ColorUtils.rgbToHsv(255, 0, 0);
      expect(hsv[0], closeTo(0, 1));
      expect(hsv[1], closeTo(1.0, 0.01));
      expect(hsv[2], closeTo(1.0, 0.01));
    });

    test('pure green has hue ~120', () {
      final hsv = ColorUtils.rgbToHsv(0, 255, 0);
      expect(hsv[0], closeTo(120, 1));
    });

    test('pure blue has hue ~240', () {
      final hsv = ColorUtils.rgbToHsv(0, 0, 255);
      expect(hsv[0], closeTo(240, 1));
    });

    test('gray has zero saturation', () {
      final hsv = ColorUtils.rgbToHsv(128, 128, 128);
      expect(hsv[1], closeTo(0, 0.01));
    });
  });

  group('ColorUtils.determineUndertone', () {
    test('high b value → warm', () {
      expect(ColorUtils.determineUndertone(60, 18, 25), 'warm');
    });

    test('low b value → cool', () {
      expect(ColorUtils.determineUndertone(60, 8, -10), 'cool');
    });

    test('moderate values → neutral', () {
      expect(ColorUtils.determineUndertone(60, 8, 5), 'neutral');
    });
  });

  group('ColorUtils.determineDepth', () {
    test('L > 80 → fair', () {
      expect(ColorUtils.determineDepth(85), 'fair');
    });

    test('L 70-80 → light', () {
      expect(ColorUtils.determineDepth(75), 'light');
    });

    test('L 55-70 → medium', () {
      expect(ColorUtils.determineDepth(60), 'medium');
    });

    test('L 40-55 → tan', () {
      expect(ColorUtils.determineDepth(45), 'tan');
    });

    test('L < 40 → deep', () {
      expect(ColorUtils.determineDepth(30), 'deep');
    });
  });

  group('ColorUtils.determineSeason', () {
    test('warm + fair → spring', () {
      expect(ColorUtils.determineSeason('warm', 'fair'), 'spring');
    });

    test('warm + deep → autumn', () {
      expect(ColorUtils.determineSeason('warm', 'deep'), 'autumn');
    });

    test('cool + fair → summer', () {
      expect(ColorUtils.determineSeason('cool', 'fair'), 'summer');
    });

    test('cool + deep → winter', () {
      expect(ColorUtils.determineSeason('cool', 'deep'), 'winter');
    });

    test('neutral + medium → summer', () {
      expect(ColorUtils.determineSeason('neutral', 'medium'), 'summer');
    });
  });

  group('ColorUtils.labDistance', () {
    test('identical points → distance 0', () {
      final d = ColorUtils.labDistance([50.0, 10.0, 10.0], [50.0, 10.0, 10.0]);
      expect(d, 0);
    });

    test('distance is symmetric', () {
      final a = [50.0, 10.0, 10.0];
      final b = [60.0, 20.0, 15.0];
      expect(ColorUtils.labDistance(a, b), closeTo(ColorUtils.labDistance(b, a), 0.001));
    });

    test('distance increases with difference', () {
      final base = [50.0, 10.0, 10.0];
      final close = [52.0, 11.0, 11.0];
      final far = [70.0, 30.0, 30.0];
      expect(ColorUtils.labDistance(base, close), lessThan(ColorUtils.labDistance(base, far)));
    });
  });

  group('ColorUtils.kMeansLab', () {
    test('returns empty for empty input', () {
      final result = ColorUtils.kMeansLab([], k: 3);
      expect(result, isEmpty);
    });

    test('returns fewer clusters than k when fewer pixels', () {
      final pixels = [
        [50.0, 10.0, 10.0],
        [55.0, 12.0, 12.0],
      ];
      final result = ColorUtils.kMeansLab(pixels, k: 5);
      expect(result.length, 2); // can't have more clusters than pixels
    });

    test('cluster counts sum to input size', () {
      final random = Random(42);
      final pixels = List.generate(
        200,
        (_) => [
          40.0 + random.nextDouble() * 40,
          5.0 + random.nextDouble() * 25,
          5.0 + random.nextDouble() * 25,
        ],
      );
      final result = ColorUtils.kMeansLab(pixels, k: 4, maxIterations: 10);
      final totalCount = result.fold(0, (sum, c) => sum + c.count);
      expect(totalCount, pixels.length);
    });

    test('clusters converge (centroid movement is small)', () {
      // Generate two tight groups
      final pixels = <List<double>>[];
      for (var i = 0; i < 50; i++) {
        pixels.add([50.0 + (i % 3), 15.0 + (i % 2), 10.0]); // group 1
        pixels.add([75.0 + (i % 3), 25.0 + (i % 2), 20.0]); // group 2
      }
      final result = ColorUtils.kMeansLab(pixels, k: 2, maxIterations: 30);
      // The two centroids should be well-separated
      expect(result.length, 2);
      final dist = ColorUtils.labDistance(result[0].centroid, result[1].centroid);
      expect(dist, greaterThan(15)); // groups are ~25 apart in L
    });
  });

  group('LabCluster.isLikelySkin', () {
    test('typical medium skin LAB values → true', () {
      // ~medium skin: L=55, a=18, b=18
      final cluster = LabCluster(centroid: [55, 18, 18], count: 100);
      expect(cluster.isLikelySkin, true);
    });

    test('very dark non-skin pixel → false', () {
      // L=5, a=0, b=0 — too dark for skin
      final cluster = LabCluster(centroid: [5, 0, 0], count: 10);
      expect(cluster.isLikelySkin, false);
    });

    test('bright blue sky pixel → false', () {
      // L=70, a=-10, b=-30
      final cluster = LabCluster(centroid: [70, -10, -30], count: 10);
      expect(cluster.isLikelySkin, false);
    });
  });
}
