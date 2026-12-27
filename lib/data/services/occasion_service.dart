import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:teinte/core/constants/app_constants.dart';
import 'package:teinte/core/constants/env_config.dart';
import 'package:teinte/data/models/occasion_palette.dart';

class OccasionService {
  OccasionService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Map<String, String> _noteCache = {};

  /// Filter the user's recommended colors by occasion rules, then fetch
  /// a short style note from Groq. Falls back to a local note if offline.
  Future<OccasionPalette> getOccasionPalette({
    required String occasion,
    required List<String> userColors,
    required String season,
    required String undertone,
  }) async {
    final preferred = AppConstants.occasionColorPreferences[occasion] ?? [];

    // Prioritize user's colors that match the occasion's preference list,
    // then fill with remaining user colors up to 6.
    final matched = userColors
        .where((c) => preferred.any((p) => p.toLowerCase() == c.toLowerCase()))
        .toList();
    final remaining = userColors
        .where((c) => !matched.contains(c))
        .toList();
    final emphasized = [...matched, ...remaining].take(6).toList();

    // Fetch style note from Groq (or fallback)
    final styleNote = await _fetchStyleNote(
      occasion: occasion,
      season: season,
      undertone: undertone,
      colors: emphasized,
    );

    return OccasionPalette(
      occasion: occasion,
      emphasizedColors: emphasized,
      styleNote: styleNote,
    );
  }

  Future<String> _fetchStyleNote({
    required String occasion,
    required String season,
    required String undertone,
    required List<String> colors,
  }) async {
    final promptTemplate = AppConstants.occasionPrompts[occasion];
    if (promptTemplate == null) return _localNote(occasion, colors);

    if (!EnvConfig.isConfigured) return _localNote(occasion, colors);

    final cacheKey = '$occasion|$season|$undertone|${colors.join(',')}';
    final cached = _noteCache[cacheKey];
    if (cached != null) return cached;

    try {
      final response = await _client
          .post(
        Uri.parse('${EnvConfig.groqBaseUrl}/chat/completions'),
        headers: {
          'Authorization': 'Bearer ${await FirebaseAuth.instance.currentUser?.getIdToken()}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': EnvConfig.groqModel,
          'messages': [
            {
              'role': 'system',
              'content':
              'You are Teinte, a concise style advisor. Keep responses under 2 sentences.',
            },
            {
              'role': 'user',
              'content':
              '$promptTemplate\n\n'
                  'User is a $season season with $undertone undertone.\n'
                  'Colors to use: ${colors.join(', ')}.',
            },
          ],
          'temperature': 0.7,
          'max_tokens': 100,
        }),
      )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final note = data['choices'][0]['message']['content'] as String;
        _noteCache[cacheKey] = note;
        return note;
      }
      return _localNote(occasion, colors);
    } catch (_) {
      return _localNote(occasion, colors);
    }
  }

  String _localNote(String occasion, List<String> colors) {
    final top = colors.take(3).join(', ');
    switch (occasion) {
      case 'work':
        return 'Stick to $top for a polished, professional look that commands respect.';
      case 'interview':
        return 'Go with $top to project confidence and competence.';
      case 'date':
        return '$top will create a warm, memorable impression tonight.';
      case 'wedding':
        return 'For a wedding, $top keeps you elegant without overshadowing the couple.';
      case 'everyday':
        return 'Keep it easy with $top for a effortlessly stylish day.';
      default:
        return 'Try $top to make the most of your palette.';
    }
  }
}