import 'package:flutter/material.dart';
import 'package:teinte/core/utils/color_utils.dart';

/// Maps color name strings (from AnalysisResult) to actual Color objects.
class ColorPalette {
  ColorPalette._();

  static const Map<String, Color> _map = {
    // Spring
    'coral': Color(0xFFFF7F7F),
    'peach': Color(0xFFFFDAB9),
    'golden yellow': Color(0xFFFFD700),
    'warm red': Color(0xFFE2583E),
    'navy': Color(0xFF1B3A5C),
    'cream': Color(0xFFFFFDD0),
    'aqua': Color(0xFF71D9E4),
    // Summer
    'mauve': Color(0xFFE0B0FF),
    'rose': Color(0xFFFF007F),
    'lavender': Color(0xFFC5B3D3),
    'soft blue': Color(0xFF7EC8E3),
    'plum': Color(0xFF8E4585),
    'burgundy': Color(0xFF800020),
    'taupe': Color(0xFFB38B6D),
    // Autumn
    'rust': Color(0xFFB7410E),
    'olive': Color(0xFF808000),
    'mustard': Color(0xFFFFDB58),
    'burnt orange': Color(0xFFCC5500),
    'teal': Color(0xFF008080),
    'brown': Color(0xFF8B4513),
    'forest green': Color(0xFF228B22),
    // Winter
    'black': Color(0xFF1A1A1A),
    'white': Color(0xFFF5F5F5),
    'red': Color(0xFFDC143C),
    'emerald': Color(0xFF50C878),
    'royal blue': Color(0xFF4169E1),
    'hot pink': Color(0xFFFF69B4),
    'silver': Color(0xFFC0C0C0),
    // Avoids
    'dark purple': Color(0xFF301934),
    'neon colors': Color(0xFF39FF14),
    'muted gray': Color(0xFF8B8682),
    'warm browns': Color(0xFFA0522D),
    'pastel pink': Color(0xFFFFD1DC),
    'icy blue': Color(0xFFD6ECEF),
    'bright white': Color(0xFFFDFDFF),
    'camel': Color(0xFFC19A6B),
    'pastels': Color(0xFFFFD1E8),
  };

  static Color fromName(String name) {
    final key = name.toLowerCase().trim();
    return _map[key] ?? _fallback(key);
  }

  static Color _fallback(String name) {
    final hash = name.hashCode;
    final hue = (hash % 360).abs().toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.45, 0.65).toColor();
  }

  /// Parse "#RRGGBB" hex string to Color
  static Color fromHex(String hex) {
    final buffer = StringBuffer();
    final clean = hex.replaceFirst('#', '');
    if (clean.length == 6) buffer.write('ff');
    buffer.write(clean);
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// Color to "#RRGGBB" hex string
  static String toHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  }

  /// Convert a Color to LAB values via color_utils
  static List<double> colorToLab(Color color) {
    return ColorUtils.rgbToLab(
      (color.r * 255.0).round().clamp(0, 255),
      (color.g * 255.0).round().clamp(0, 255),
      (color.b * 255.0).round().clamp(0, 255),
    );
  }
}
