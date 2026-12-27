import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:teinte/blocs/analysis/analysis_bloc.dart';
import 'package:teinte/blocs/auth/auth_bloc.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/occasion_palette.dart';
import 'package:teinte/data/services/occasion_service.dart';
import 'package:teinte/presentation/widgets/occasion_chip_bar.dart';
import 'package:teinte/presentation/widgets/occasion_palette_view.dart';
import 'package:teinte/presentation/widgets/palette_card.dart';
import 'package:teinte/presentation/widgets/teinte_gradient.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<AnalysisBloc>().add(
        AnalysisLoadHistory(userId: authState.profile.uid),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.go('/capture'),
        ),
      ),
      body: BlocListener<AnalysisBloc, AnalysisState>(
        listener: (context, state) {
          if (state is AnalysisDeleted) _loadHistory();
        },
        child: BlocBuilder<AnalysisBloc, AnalysisState>(
          builder: (context, state) {
            if (state is AnalysisLoading) {
              return Center(
                child: TeinteGradientLoader(size: 60),
              );
            }

            if (state is AnalysisHistoryLoaded) {
              if (state.analyses.isEmpty) {
                return _EmptyState();
              }

              return RefreshIndicator(
                color: AppColors.lavender,
                onRefresh: () async => _loadHistory(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  itemCount: state.analyses.length,
                  itemBuilder: (context, index) {
                    return _HistoryCard(
                      analysis: state.analyses[index],
                      onDelete: () {
                        final authState = context.read<AuthBloc>().state;
                        if (authState is Authenticated) {
                          context.read<AnalysisBloc>().add(AnalysisDelete(
                            userId: authState.profile.uid,
                            analysisId: state.analyses[index].id,
                          ));
                        }
                      },
                    );
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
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
                  Icons.history_rounded,
                  size: 32,
                  color: AppColors.lavender,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'No analyses yet',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Your color analysis results will appear here',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => context.go('/capture'),
              icon: const Icon(Icons.camera_alt_outlined, size: 18),
              label: const Text('Start First Analysis'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  final AnalysisResult analysis;
  final VoidCallback? onDelete;

  const _HistoryCard({
    required this.analysis,
    this.onDelete,
  });

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  String? _selectedOccasion;
  OccasionPalette? _occasionPalette;
  bool _loadingOccasion = false;
  bool _expanded = false;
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
        userColors: widget.analysis.recommendedColors,
        season: widget.analysis.season,
        undertone: widget.analysis.undertone,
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
    final analysis = widget.analysis;
    final date = DateFormat('MMM d, yyyy \u00b7 h:mm a').format(analysis.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.dustyRose,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SeasonMark(
                    season: analysis.season,
                    size: 44,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          date,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_capitalize(analysis.undertone)} undertone \u00b7 ${_capitalize(analysis.depth)} depth',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.lavender.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _capitalize(analysis.season),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.lavender,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                  if (widget.onDelete != null) ...[
                    IconButton(
                      icon: const Icon(
                        Icons.ios_share_rounded,
                        size: 18,
                      ),
                      color: AppColors.textTertiary,
                      onPressed: () {
                        if (!_expanded) {
                          setState(() => _expanded = true);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            PaletteCard.shareCardWith(
                                _paletteCardKey, analysis);
                          });
                        } else {
                          PaletteCard.shareCardWith(_paletteCardKey, analysis);
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                      ),
                      color: AppColors.textTertiary,
                      onPressed: widget.onDelete,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: OccasionChipBar(
                selected: _selectedOccasion,
                onSelected: _onOccasionSelected,
              ),
            ),
            if (_loadingOccasion)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: OccasionPaletteView(palette: _occasionPalette!),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Center(
                child: PaletteCard(
                  result: analysis,
                  cardKey: _paletteCardKey,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
