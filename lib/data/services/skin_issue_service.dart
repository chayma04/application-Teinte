import 'dart:math';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:teinte/core/utils/color_utils.dart';

/// Rough colour heuristics, NOT a diagnosis. Thresholds need tuning.
/// Acne and dryness need a trained model and are not detected.
class SkinIssueService {
  Future<List<String>> detectIssues({
    required Uint8List imageBytes,
    required int imageWidth,
    required int imageHeight,
    required List<int> faceBoundingBox,
  }) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) return [];
    final image = img.bakeOrientation(decoded);
    final [left, top, right, bottom] = faceBoundingBox;
    final w = right - left, h = bottom - top;

    // LAB samples of a patch given as fractions of the face box.
    List<List<double>> patch(double fx, double fy) {
      final out = <List<double>>[];
      for (var y = top + (h * fy).round(); y < top + (h * (fy + 0.08)).round(); y += 2) {
        for (var x = left + (w * fx).round(); x < left + (w * (fx + 0.14)).round(); x += 2) {
          if (x < 0 || y < 0 || x >= image.width || y >= image.height) continue;
          final p = image.getPixel(x, y);
          out.add(ColorUtils.rgbToLab(p.r.toInt(), p.g.toInt(), p.b.toInt()));
        }
      }
      return out;
    }

    double mean(List<List<double>> s, int i) =>
        s.fold(0.0, (t, p) => t + p[i]) / s.length;

    final cheeks = [...patch(0.18, 0.58), ...patch(0.68, 0.58)];
    final underEyes = [...patch(0.22, 0.46), ...patch(0.64, 0.46)];
    final forehead = patch(0.43, 0.14);
    if (cheeks.isEmpty || underEyes.isEmpty || forehead.isEmpty) return [];

    final cheekL = mean(cheeks, 0);
    final deviation = sqrt(cheeks.fold(0.0, (t, p) => t + pow(p[0] - cheekL, 2)) / cheeks.length);

    return [
      if (mean(cheeks, 1) - mean(forehead, 1) > 4) 'mild_redness',
      if (cheekL - mean(underEyes, 0) > 8) 'dark_circles',
      if (deviation > 7) 'uneven_tone',
    ];
  }
}