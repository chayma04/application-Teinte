import 'package:flutter/material.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/core/theme/color_palette.dart';
import 'package:teinte/data/models/occasion_palette.dart';

class OccasionPaletteView extends StatelessWidget {
  final OccasionPalette palette;

  const OccasionPaletteView({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blush.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.dustyRose,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _occasionIcon(palette.occasion),
                size: 18,
                color: AppColors.lavender,
              ),
              const SizedBox(width: 8),
              Text(
                '${palette.occasion.toUpperCase()} PALETTE',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: palette.emphasizedColors
                .map((name) => _OccasionChip(
                      name: name,
                      color: ColorPalette.fromName(name),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          Text(
            palette.styleNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.inkSoft,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ],
      ),
    );
  }

  IconData _occasionIcon(String occasion) {
    switch (occasion) {
      case 'work':
        return Icons.work_outline;
      case 'interview':
        return Icons.handshake_outlined;
      case 'date':
        return Icons.favorite_outline;
      case 'wedding':
        return Icons.diamond_outlined;
      default:
        return Icons.wb_sunny_outlined;
    }
  }
}

class _OccasionChip extends StatelessWidget {
  final String name;
  final Color color;
  const _OccasionChip({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            name[0].toUpperCase() + name.substring(1),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2D2D2D),
            ),
          ),
        ],
      ),
    );
  }
}
