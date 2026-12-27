import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teinte/blocs/analysis/analysis_bloc.dart';
import 'package:teinte/blocs/auth/auth_bloc.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/core/theme/color_palette.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/wardrobe_item.dart';
import 'package:teinte/data/repositories/analysis_repository.dart';
import 'package:teinte/data/services/wardrobe_service.dart';

class WardrobeMatchScreen extends StatefulWidget {
  const WardrobeMatchScreen({super.key});

  @override
  State<WardrobeMatchScreen> createState() => _WardrobeMatchScreenState();
}

class _WardrobeMatchScreenState extends State<WardrobeMatchScreen> {
  final ImagePicker _picker = ImagePicker();
  final WardrobeService _service = WardrobeService();
  final TextEditingController _labelController = TextEditingController();

  List<WardrobeItem> _items = [];
  bool _analyzing = false;
  bool _loadingResult = true;
  AnalysisResult? _savedResult;

  String get _userId {
    final state = context.read<AuthBloc>().state;
    return state is Authenticated ? state.profile.uid : '';
  }


  @override
  void initState() {
    super.initState();
    _loadItems();
    _loadSavedResult();
  }

  /// Fall back to the latest stored analysis (app restart, History visit...).
  Future<void> _loadSavedResult() async {
    try {
      final analyses = await AnalysisRepository().getAnalyses(_userId);
      if (analyses.isNotEmpty) _savedResult = analyses.first;
    } catch (e) {
      debugPrint('Could not load last analysis: $e');
    }
    if (mounted) setState(() => _loadingResult = false);
  }

  CollectionReference<Map<String, dynamic>> get _wardrobe => FirebaseFirestore
      .instance
      .collection('users')
      .doc(_userId)
      .collection('wardrobe');

  Future<void> _loadItems() async {
    try {
      final snap = await _wardrobe.orderBy('createdAt', descending: true).get();
      if (!mounted) return;
      setState(() {
        _items = snap.docs.map((d) => WardrobeItem.fromJson(d.data())).toList();
      });
    } catch (e) {
      debugPrint('Could not load wardrobe: $e');
    }
  }

  AnalysisResult? get _lastResult {
    final state = context.read<AnalysisBloc>().state;
    if (state is AnalysisComplete) return state.result;
    return _savedResult;
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    // Show label dialog
    _labelController.clear();
    final label = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Name this item'),
        content: TextField(
          controller: _labelController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'e.g. blue denim jacket',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(_labelController.text.trim()),
            child: const Text('Analyze'),
          ),
        ],
      ),
    );

    if (label == null || label.isEmpty) return;

    final result = _lastResult;
    if (result == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Run a skin tone analysis first to use wardrobe matching.'),
          ),
        );
      }
      return;
    }

    setState(() => _analyzing = true);
    try {
      final item = await _service.analyzeAndMatch(
        imagePath: picked.path,
        label: label,
        userResult: result,
      );
      if (!mounted) return;
      setState(() {
        _items.insert(0, item);
        _analyzing = false;
      });
      await _wardrobe.doc(item.id).set(item.toJson());
    } catch (e) {
      if (mounted) {
        setState(() => _analyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteItem(String id) async {
    setState(() => _items.removeWhere((i) => i.id == id));
    await _wardrobe.doc(id).delete();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wardrobe Match'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.go('/capture'),
        ),
      ),
      body: _lastResult == null
          ? (_loadingResult
          ? const Center(child: CircularProgressIndicator())
          : _NoAnalysisState())
          : Column(
        children: [
          if (_analyzing)
            const LinearProgressIndicator(
              color: AppColors.lavender,
              minHeight: 2,
            ),
          Expanded(
            child: _items.isEmpty
                ? _EmptyState(onTap: _pickAndAnalyze)
                : _ItemList(
              items: _items,
              onDelete: _deleteItem,
            ),
          ),
        ],
      ),
      floatingActionButton: _lastResult != null
          ? FloatingActionButton(
        onPressed: _analyzing
            ? null
            : () => _showSourcePicker(context),
        backgroundColor: AppColors.lavender,
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,
    );
  }

  void _showSourcePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dustyRose,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickAndAnalyze(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickAndAnalyze(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─── Empty state ───

class _EmptyState extends StatelessWidget {
  final ValueChanged<ImageSource> onTap;
  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blush,
              ),
              child: const Icon(
                Icons.checkroom_outlined,
                size: 36,
                color: AppColors.lavender,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Match your wardrobe',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Photograph or pick a clothing item to see\nhow well it matches your color palette.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => onTap(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Choose a clothing item'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── No analysis state ───

class _NoAnalysisState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.dustyRose.withValues(alpha: 0.3),
              ),
              child: const Icon(
                Icons.face_outlined,
                size: 36,
                color: AppColors.lavender,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Analysis required',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Run a skin tone analysis first so we know\nyour palette to match against.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => context.go('/capture'),
              icon: const Icon(Icons.camera_alt_outlined, size: 18),
              label: const Text('Start Analysis'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Item list ───

class _ItemList extends StatelessWidget {
  final List<WardrobeItem> items;
  final ValueChanged<String> onDelete;

  const _ItemList({required this.items, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      itemCount: items.length,
      itemBuilder: (context, index) => _ItemCard(
        item: items[index],
        onDelete: () => onDelete(items[index].id),
      ),
    );
  }
}

// ─── Item card ───

class _ItemCard extends StatelessWidget {
  final WardrobeItem item;
  final VoidCallback onDelete;

  const _ItemCard({required this.item, required this.onDelete});

  Color get _dominantColor => ColorPalette.fromHex(item.dominantColorHex);

  Color get _ratingColor {
    switch (item.matchRating) {
      case 'great':
        return const Color(0xFF4CAF50);
      case 'okay':
        return const Color(0xFFFFC107);
      case 'avoid':
        return const Color(0xFFE57373);
      default:
        return AppColors.textTertiary;
    }
  }

  String get _ratingLabel {
    switch (item.matchRating) {
      case 'great':
        return 'Great Match';
      case 'okay':
        return 'Okay Match';
      case 'avoid':
        return 'Clashes';
      default:
        return 'Unknown';
    }
  }

  IconData get _ratingIcon {
    switch (item.matchRating) {
      case 'great':
        return Icons.check_circle;
      case 'okay':
        return Icons.remove_circle_outline;
      case 'avoid':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Color swatch
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _dominantColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.6),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _dominantColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(_ratingIcon, size: 14, color: _ratingColor),
                      const SizedBox(width: 4),
                      Text(
                        _ratingLabel,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _ratingColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ΔE ${item.deltaE.toStringAsFixed(1)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              color: AppColors.textTertiary,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}