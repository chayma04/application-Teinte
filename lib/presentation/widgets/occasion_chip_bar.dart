import 'package:flutter/material.dart';
import 'package:teinte/core/constants/app_constants.dart';
import 'package:teinte/core/theme/app_theme.dart';

class OccasionChipBar extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;

  const OccasionChipBar({
    super.key,
    this.selected,
    required this.onSelected,
  });

  static const _icons = {
    'everyday': Icons.wb_sunny_outlined,
    'work': Icons.work_outline,
    'interview': Icons.handshake_outlined,
    'date': Icons.favorite_outline,
    'wedding': Icons.diamond_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: AppConstants.occasions.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final occasion = AppConstants.occasions[index];
          final isSelected = occasion == selected;
          return GestureDetector(
            onTap: () => onSelected(isSelected ? null : occasion),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.lavender.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.lavender
                      : AppColors.dustyRose.withValues(alpha: 0.3),
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.lavender.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _icons[occasion] ?? Icons.circle,
                    size: 16,
                    color: isSelected
                        ? AppColors.lavender
                        : AppColors.inkSoft,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    occasion[0].toUpperCase() + occasion.substring(1),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.lavender
                          : AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
