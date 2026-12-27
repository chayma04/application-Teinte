import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/core/theme/color_palette.dart';
import 'package:teinte/data/models/analysis_result.dart';

class PaletteCard extends StatelessWidget {
  final AnalysisResult result;
  final GlobalKey _cardKey;
  final String? userName;

  PaletteCard({
    super.key,
    this.userName,
    required this.result,
    GlobalKey? cardKey,
  }) : _cardKey = cardKey ?? GlobalKey();

  Future<void> shareCard() => shareCardWith(_cardKey, result);

  /// Share the rendered card for [cardKey] (must be mounted in the tree).
  static Future<void> shareCardWith(
    GlobalKey cardKey,
    AnalysisResult result,
  ) async {
    try {
      final boundary = cardKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final buffer = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File(
          '${tempDir.path}/teinte_palette_${result.id.substring(0, 8)}.png');
      await file.writeAsBytes(buffer);

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: 'My color season is ${_capitalize(result.season)}! '
            'Discover yours with Teinte.',
      );
    } catch (_) {
      // Silently fail — share is best-effort
    }
  }

  @override
  Widget build(BuildContext context) {
    final recColors =
        result.recommendedColors.take(6).toList();
    final avoidColors =
        result.avoidColors.take(3).toList();

    return RepaintBoundary(
      key: _cardKey,
      child: Container(
        width: 340,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFBEFEF),
              Color(0xFFFFE2E2),
              Color(0xFFF5CBCB),
              Color(0xFFC5B3D3),
            ],
            stops: [0.0, 0.33, 0.66, 1.0],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Subtle signature circles
            Positioned(
              top: -30,
              right: -30,
              child: _signatureCircle(80, 0.12),
            ),
            Positioned(
              bottom: -20,
              left: -20,
              child: _signatureCircle(60, 0.08),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: title + season badge
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TEINTE',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 3,
                                color: Color(0xFF8B7B8B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (userName != null)
                              Text(
                                userName!,
                                style: const TextStyle(
                                  fontFamily: 'Playfair Display',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2D2D2D),
                                ),
                              ),
                          ],
                        ),
                      ),
                      _SeasonBadge(season: result.season),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Identity row: undertone + depth
                  Row(
                    children: [
                      _InfoChip(
                        label: 'UNDERTONE',
                        value: result.undertone.toUpperCase(),
                      ),
                      const SizedBox(width: 12),
                      _InfoChip(
                        label: 'DEPTH',
                        value: result.depth.toUpperCase(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Recommended colors
                  const Text(
                    'YOUR PALETTE',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: Color(0xFF8B7B8B),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: recColors
                        .map((name) => _SwatchChip(
                              name: name,
                              color: ColorPalette.fromName(name),
                            ))
                        .toList(),
                  ),

                  if (avoidColors.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'AVOID',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
        color: Color(0xFFB09090),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: avoidColors
                          .map((name) => _SwatchChip(
                                name: name,
                                color: ColorPalette.fromName(name),
                                isAvoid: true,
                              ))
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Footer
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'teinte.app',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            color: Color(0xFFB0A0B0),
                          ),
                        ),
                      ),
                      Text(
                        _formatDate(result.timestamp),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: Color(0xFFB0A0B0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signatureCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

class _SeasonBadge extends StatelessWidget {
  final String season;
  const _SeasonBadge({required this.season});

  static const _seasonColors = {
    'spring': Color(0xFFE8945A),
    'summer': Color(0xFFC593D3),
    'autumn': Color(0xFFB5651D),
    'winter': Color(0xFF5B8FA8),
  };

  @override
  Widget build(BuildContext context) {
    final color = _seasonColors[season.toLowerCase()] ?? AppColors.lavender;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        season.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: color,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: Color(0xFF8B7B8B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D2D2D),
          ),
        ),
      ],
    );
  }
}

class _SwatchChip extends StatelessWidget {
  final String name;
  final Color color;
  final bool isAvoid;
  const _SwatchChip({
    required this.name,
    required this.color,
    this.isAvoid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: isAvoid
            ? Border.all(
                color: const Color(0xFFD4A0A0).withValues(alpha: 0.4),
                width: 1,
              )
            : null,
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
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isAvoid ? const Color(0xFF8B7B8B) : const Color(0xFF2D2D2D),
              decoration: isAvoid ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }
}
