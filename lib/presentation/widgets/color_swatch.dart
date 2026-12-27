import 'package:flutter/material.dart';
import 'package:teinte/core/theme/app_theme.dart';

class ColorSwatchChip extends StatelessWidget {
  final String colorName;
  final bool recommended;

  const ColorSwatchChip({
    super.key,
    required this.colorName,
    this.recommended = true,
  });

  static const Map<String, Color> _colorMap = {
    'coral': Color(0xFFFF7F50),
    'peach': Color(0xFFFFDAB9),
    'golden yellow': Color(0xFFFFD700),
    'warm red': Color(0xFFDC143C),
    'navy': Color(0xFF000080),
    'cream': Color(0xFFFFFDD0),
    'aqua': Color(0xFF00CED1),
    'mauve': Color(0xFFE0B0FF),
    'rose': Color(0xFFE8929C),
    'lavender': Color(0xFFD6C6E1),
    'soft blue': Color(0xFF6FA3EF),
    'plum': Color(0xFF8E4585),
    'burgundy': Color(0xFF800020),
    'taupe': Color(0xFFB38B6D),
    'rust': Color(0xFFB7410E),
    'olive': Color(0xFF808000),
    'mustard': Color(0xFFFFDB58),
    'burnt orange': Color(0xFFCC5500),
    'teal': Color(0xFF008080),
    'brown': Color(0xFF8B4513),
    'forest green': Color(0xFF228B22),
    'black': Color(0xFF2E2233),
    'white': Color(0xFFFFF8F8),
    'red': Color(0xFFC94060),
    'emerald': Color(0xFF50C878),
    'royal blue': Color(0xFF4169E1),
    'hot pink': Color(0xFFD4608A),
    'silver': Color(0xFFC0C0C0),
    'gray': Color(0xFF9B8FA3),
    'mint': Color(0xFF98D4B8),
    'camel': Color(0xFFC19A6B),
    'cobalt': Color(0xFF0047AB),
    'magenta': Color(0xFFC850A0),
    'charcoal': Color(0xFF36454F),
    'pastel pink': Color(0xFFFFD1DC),
    'icy blue': Color(0xFFD6ECEF),
    'bright white': Color(0xFFF8F8FF),
    'neon colors': Color(0xFFD4608A),
    'muted gray': Color(0xFFB0A8B8),
    'warm browns': Color(0xFFA0522D),
    'pastels': Color(0xFFFADADD),
  };

  Color get _color => _colorMap[colorName.toLowerCase()] ?? AppColors.lavender;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: recommended
            ? AppColors.lavender.withValues(alpha: 0.08)
            : AppColors.mutedErrorBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: recommended
              ? AppColors.lavender.withValues(alpha: 0.25)
              : AppColors.mutedError.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
              border: Border.all(
                color: _color.withValues(alpha: 0.2),
                width: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            colorName[0].toUpperCase() + colorName.substring(1),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}
