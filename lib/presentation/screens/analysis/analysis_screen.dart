import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:teinte/blocs/analysis/analysis_bloc.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/occasion_palette.dart';
import 'package:teinte/data/services/occasion_service.dart';
import 'package:teinte/presentation/widgets/color_swatch.dart';
import 'package:teinte/presentation/widgets/occasion_chip_bar.dart';
import 'package:teinte/presentation/widgets/occasion_palette_view.dart';
import 'package:teinte/presentation/widgets/palette_card.dart';
import 'package:teinte/presentation/widgets/teinte_gradient.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/capture');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Results'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => context.go('/capture'),
          ),
        ),
        body: BlocConsumer<AnalysisBloc, AnalysisState>(
          listener: (context, state) {
            if (state is AnalysisError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.mutedError,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is AnalysisDetectingFace ||
                state is AnalysisExtractingTone ||
                state is AnalysisGeneratingAdvice) {
              return _LoadingView(state: state);
            }
            if (state is AnalysisComplete) {
              return _ResultsView(result: state.result);
            }
            if (state is AnalysisError) {
              return _ErrorView(message: state.message);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ─── Loading: the signature gradient spinning ───

class _LoadingView extends StatefulWidget {
  final AnalysisState state;
  const _LoadingView({required this.state});

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView> {
  _LoadingStep _getStep() {
    final s = widget.state;
    if (s is AnalysisDetectingFace) {
      return const _LoadingStep(
        label: 'DETECTING',
        title: 'Reading your face',
        subtitle: 'Finding landmarks and skin regions',
        step: 1,
      );
    }
    if (s is AnalysisExtractingTone) {
      return const _LoadingStep(
        label: 'EXTRACTING',
        title: 'Mapping your skin tone',
        subtitle: 'Analyzing color in LAB space',
        step: 2,
      );
    }
    if (s is AnalysisGeneratingAdvice) {
      return _LoadingStep(
        label: 'GENERATING',
        title: 'Crafting your palette',
        subtitle:
            '${s.skinTone.undertone.name} undertone \u00b7 ${s.skinTone.depth.name} depth',
        step: 3,
      );
    }
    return const _LoadingStep(
      label: 'PREPARING',
      title: 'Getting ready',
      subtitle: '',
      step: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = _getStep();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TeinteGradientLoader(
              size: 130,
              label: step.label,
            ),
            const SizedBox(height: 36),
            // Step indicator dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final isActive = i < step.step;
                final isCurrent = i == step.step - 1;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isCurrent ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.lavender
                        : AppColors.lavender.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            Text(
              step.title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              step.subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingStep {
  final String label;
  final String title;
  final String subtitle;
  final int step;
  const _LoadingStep({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.step,
  });
}

// ─── Results: staged reveal ───

class _ResultsView extends StatefulWidget {
  final AnalysisResult result;
  const _ResultsView({required this.result});

  @override
  State<_ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<_ResultsView> {
  String? _selectedOccasion;
  OccasionPalette? _occasionPalette;
  bool _loadingOccasion = false;
  final _occasionService = OccasionService();
  final _paletteCardKey = GlobalKey();

  Future<void> _onOccasionSelected(String? occasion) async {
    if (occasion == null) {
      setState(() {
        _selectedOccasion = null;
        _occasionPalette = null;
      });
      return;
    }
    setState(() {
      _selectedOccasion = occasion;
      _loadingOccasion = true;
    });
    try {
      final palette = await _occasionService.getOccasionPalette(
        occasion: occasion,
        userColors: widget.result.recommendedColors,
        season: widget.result.season,
        undertone: widget.result.undertone,
      );
      if (mounted) {
        setState(() {
          _occasionPalette = palette;
          _loadingOccasion = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingOccasion = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          sliver: SliverList.list(
            children: [
              // Stage 1: Season reveal
              _SeasonReveal(result: result),
              const SizedBox(height: 28),

              // Stage 2: Palette
              Text(
                'YOUR PALETTE',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 14),
              _ColorSection(
                title: 'Wear these',
                colors: result.recommendedColors,
                recommended: true,
              ),
              const SizedBox(height: 12),
              _ColorSection(
                title: 'Avoid these',
                colors: result.avoidColors,
                recommended: false,
              ),
              const SizedBox(height: 28),

              // Occasion filter
              Text(
                'OCCASION MODE',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 14),
              OccasionChipBar(
                selected: _selectedOccasion,
                onSelected: _onOccasionSelected,
              ),
              const SizedBox(height: 14),
              if (_loadingOccasion)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.lavender,
                      ),
                    ),
                  ),
                )
              else if (_occasionPalette != null)
                OccasionPaletteView(palette: _occasionPalette!),
              const SizedBox(height: 28),

              // Stage 3: Advice
              Text(
                'YOUR ADVICE',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 14),
              _AdviceBlock(advice: result.adviceText),
              const SizedBox(height: 28),

              // Disclaimer
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.dustyRose.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'For informational purposes only. Not medical advice.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),

              // Palette Card preview + share
              Text(
                'YOUR PALETTE CARD',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 14),
              Center(
                child: PaletteCard(
                  result: widget.result,
                  cardKey: _paletteCardKey,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    PaletteCard.shareCardWith(_paletteCardKey, widget.result);
                  },
                  icon: const Icon(Icons.ios_share, size: 18),
                  label: const Text('Share Palette Card'),
                ),
              ),
              const SizedBox(height: 28),

              // Action
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/chat'),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Chat with Teinte'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/wardrobe'),
                  icon: const Icon(Icons.checkroom_outlined, size: 18),
                  label: const Text('Match Wardrobe'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<AnalysisBloc>().add(const AnalysisReset());
                    context.go('/capture');
                  },
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('New Analysis'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Season reveal: the hero moment ───

class _SeasonReveal extends StatelessWidget {
  final AnalysisResult result;
  const _SeasonReveal({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.dustyRose,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          SeasonMark(
            season: result.season,
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            '${_capitalize(result.season)} Season',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 12),
          // Info chips as clean labels
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _InfoTag(
                label: 'UNDERTONE',
                value: result.undertone.toUpperCase(),
              ),
              const SizedBox(width: 20),
              _InfoTag(
                label: 'DEPTH',
                value: result.depth.toUpperCase(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

// ─── Color section ───

class _ColorSection extends StatelessWidget {
  final String title;
  final List<String> colors;
  final bool recommended;

  const _ColorSection({
    required this.title,
    required this.colors,
    required this.recommended,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: colors
                .map((c) => ColorSwatchChip(
                      colorName: c,
                      recommended: recommended,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Advice block ───

class _AdviceBlock extends StatelessWidget {
  final String advice;
  const _AdviceBlock({required this.advice});

  @override
  Widget build(BuildContext context) {
    final sections = _parseAdvice(advice);

    return Container(
      padding: const EdgeInsets.all(18),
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
        children: sections.map((section) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (section.title != null) ...[
                  Text(
                    section.title!,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                  ),
                  const SizedBox(height: 8),
                ],
                ...section.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '\u2022  ',
                            style: TextStyle(color: AppColors.lavender),
                          ),
                          Expanded(
                            child: Text(
                              item,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  List<_AdviceSection> _parseAdvice(String text) {
    final sections = <_AdviceSection>[];
    final lines = text.split('\n');
    _AdviceSection? current;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      if (trimmed.startsWith('**') && trimmed.endsWith('**')) {
        current = _AdviceSection(
          title: trimmed.replaceAll('*', '').trim(),
          items: [],
        );
        sections.add(current);
      } else if (trimmed.startsWith('#')) {
        current = _AdviceSection(
          title: trimmed.replaceAll(RegExp(r'^#+\s*'), '').trim(),
          items: [],
        );
        sections.add(current);
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('• ')) {
        final item = trimmed.substring(2).trim();
        if (current != null) {
          current.items.add(item);
        } else {
          current = _AdviceSection(title: null, items: [item]);
          sections.add(current);
        }
      } else {
        if (current != null && current.items.isNotEmpty) {
          current.items.add(trimmed);
        } else {
          current = _AdviceSection(title: null, items: [trimmed]);
          sections.add(current);
        }
      }
    }

    return sections;
  }
}

class _AdviceSection {
  final String? title;
  final List<String> items;
  _AdviceSection({required this.title, required this.items});
}

// ─── Info tag ───

class _InfoTag extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTag({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.lavender,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

// ─── Error view ───

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TeinteGradient(
              size: 80,
              child: Center(
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 32,
                  color: AppColors.mutedError,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Analysis Failed',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () {
                context.read<AnalysisBloc>().add(const AnalysisReset());
                context.go('/capture');
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
