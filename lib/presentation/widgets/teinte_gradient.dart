import 'dart:math';
import 'package:flutter/material.dart';
import 'package:teinte/core/theme/app_theme.dart';

/// The signature soft circular gradient — cream → blush → dusty rose → lavender.
/// Used as loading indicator, photo ring, and recurring "color mark".
class TeinteGradient extends StatelessWidget {
  final double size;
  final Widget? child;
  final bool animate;

  const TeinteGradient({
    super.key,
    required this.size,
    this.child,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cream,
            AppColors.blush,
            AppColors.dustyRose,
            AppColors.lavender,
          ],
          stops: [0.0, 0.33, 0.66, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// Animated version that rotates slowly — used during analysis loading.
class TeinteGradientLoader extends StatefulWidget {
  final double size;
  final String? label;

  const TeinteGradientLoader({
    super.key,
    this.size = 120,
    this.label,
  });

  @override
  State<TeinteGradientLoader> createState() => _TeinteGradientLoaderState();
}

class _TeinteGradientLoaderState extends State<TeinteGradientLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.rotate(
              angle: _controller.value * 2 * pi,
              child: child,
            );
          },
          child: TeinteGradient(
            size: widget.size,
            child: Padding(
              padding: EdgeInsets.all(widget.size * 0.12),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cream.withValues(alpha: 0.7),
                ),
                child: Center(
                  child: widget.label != null
                      ? Text(
                          widget.label!,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: AppColors.inkSoft,
                                letterSpacing: 0,
                                fontSize: 13,
                              ),
                          textAlign: TextAlign.center,
                        )
                      : Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.lavender,
                          size: widget.size * 0.25,
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A ring variant — gradient border around a child (e.g. profile photo).
class TeinteGradientRing extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Widget child;

  const TeinteGradientRing({
    super.key,
    required this.size,
    this.strokeWidth = 3,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(strokeWidth),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cream,
            AppColors.blush,
            AppColors.dustyRose,
            AppColors.lavender,
          ],
          stops: [0.0, 0.33, 0.66, 1.0],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cream,
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// Season-specific gradient color mark.
class SeasonMark extends StatelessWidget {
  final String season;
  final double size;
  final String? letter;

  const SeasonMark({
    super.key,
    required this.season,
    this.size = 48,
    this.letter,
  });

  Color get _start {
    switch (season) {
      case 'spring':
        return const Color(0xFFFBEFEF);
      case 'summer':
        return const Color(0xFFEDE8F5);
      case 'autumn':
        return const Color(0xFFFBEFEF);
      case 'winter':
        return const Color(0xFFE8ECF5);
      default:
        return AppColors.cream;
    }
  }

  Color get _end {
    switch (season) {
      case 'spring':
        return const Color(0xFFF5C9A8);
      case 'summer':
        return const Color(0xFFB8A9CC);
      case 'autumn':
        return const Color(0xFFD4A574);
      case 'winter':
        return const Color(0xFF8B9DB5);
      default:
        return AppColors.lavender;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_start, _end],
        ),
      ),
      child: Center(
        child: Text(
          letter ?? season[0].toUpperCase(),
          style: TextStyle(
            color: _end.withValues(alpha: 0.8),
            fontWeight: FontWeight.w700,
            fontSize: size * 0.38,
          ),
        ),
      ),
    );
  }
}
