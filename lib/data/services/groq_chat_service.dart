import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:teinte/core/constants/env_config.dart';
import 'package:teinte/core/errors/app_exception.dart';
import 'package:teinte/data/models/analysis_result.dart';
import 'package:teinte/data/models/user_profile.dart';

/// Builds a dynamic system prompt from the user's profile and latest analysis,
/// then calls Groq for conversational chat responses.
class GroqChatService {
  GroqChatService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Send a chat message and get a response, with full conversation history.
  Future<String> sendMessage({
    required String userMessage,
    required List<Map<String, String>> history,
    AnalysisResult? lastAnalysis,
    UserProfile? profile,
  }) async {
    if (!EnvConfig.isConfigured) {
      throw const ApiException(
        message: 'Groq API key not configured',
        code: 'MISSING_API_KEY',
      );
    }

    final systemPrompt = _buildSystemPrompt(
      lastAnalysis: lastAnalysis,
      profile: profile,
    );

    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...history,
      {'role': 'user', 'content': userMessage},
    ];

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
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 800,
        }),
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        // Fallback to local rules
        return _localFallback(userMessage, lastAnalysis);
      }

      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } catch (e) {
      return _localFallback(userMessage, lastAnalysis);
    }
  }

  String _buildSystemPrompt({
    AnalysisResult? lastAnalysis,
    UserProfile? profile,
  }) {
    final buffer = StringBuffer();
    buffer.writeln("You are Teinte's personal color & style assistant.");

    if (lastAnalysis != null) {
      buffer.writeln();
      buffer.writeln("User's profile:");
      buffer.writeln("- Season: ${lastAnalysis.season}");
      buffer.writeln("- Undertone: ${lastAnalysis.undertone}");
      buffer.writeln("- Depth: ${lastAnalysis.depth}");
      buffer.writeln(
          "- Recommended palette: ${lastAnalysis.recommendedColors.join(', ')}");
      buffer.writeln(
          "- Colors to avoid: ${lastAnalysis.avoidColors.join(', ')}");
      if (lastAnalysis.skinFlags.isNotEmpty) {
        buffer.writeln(
            "- Skin observations: ${lastAnalysis.skinFlags.join(', ')}");
      }
    }

    if (profile?.preferences.stylePreference != null) {
      buffer.writeln(
          "- Style preference: ${profile!.preferences.stylePreference}");
    }

    if (profile?.preferences.genderPresentation != null) {
      buffer.writeln(
          '- Gender presentation: ${profile!.preferences.genderPresentation}');
    }

    buffer.writeln();
    buffer.writeln(
        'Always ground advice in this specific profile. Explain the "why" briefly when relevant (color theory, contrast). Keep answers conversational, concise (2-4 sentences unless asked for detail). Never give medical diagnoses for skin flags \u2014 general skincare guidance only.');

    return buffer.toString();
  }

  /// Simple local fallback when Groq is unreachable.
  String _localFallback(String message, AnalysisResult? lastAnalysis) {
    final lower = message.toLowerCase();
    final season = lastAnalysis?.season ?? 'your season';

    if (lower.contains('wedding') || lower.contains('formal')) {
      return 'For formal events as a $season, stick to your recommended palette '
          'for a polished, harmonious look. '
          '${lastAnalysis != null ? "Your best bets: ${lastAnalysis.recommendedColors.take(3).join(', ')}." : ""} '
          'Add elegance with metallic jewelry that complements your undertone.';
    }
    if (lower.contains('interview') || lower.contains('work') || lower.contains('job')) {
      return 'For professional settings, your $season palette naturally reads as '
          'put-together and confident. '
          '${lastAnalysis != null ? "Try ${lastAnalysis.recommendedColors.take(2).join(' or ')} for tops." : ""} '
          'Keep it classic and let your coloring do the work.';
    }
    if (lower.contains('avoid') || lower.contains('bad')) {
      return lastAnalysis != null
          ? 'Colors to steer clear of for your $season: ${lastAnalysis.avoidColors.join(', ')}. '
          'These can wash you out or clash with your undertone.'
          : 'Without your analysis data, I can\'t give specific avoid-colors. '
          'Try completing a skin tone analysis first!';
    }
    if (lower.contains('jewelry') || lower.contains('metal') || lower.contains('gold') || lower.contains('silver')) {
      return lastAnalysis?.undertone == 'warm'
          ? 'Gold, rose gold, and warm-toned metals complement your warm undertone beautifully. '
          'Try amber, coral, or turquoise gemstones.'
          : lastAnalysis?.undertone == 'cool'
          ? 'Silver, platinum, and white gold flatter your cool undertone. '
          'Try sapphire, amethyst, or aquamarine.'
          : 'With a neutral undertone, you can wear both gold and silver! '
          'Mix metals freely for a modern look.';
    }

    return 'Great question! As a $season, your coloring is unique. '
        '${lastAnalysis != null ? "Your recommended colors (${lastAnalysis.recommendedColors.take(3).join(', ')}) are a great starting point." : ""} '
        'Could you tell me more about what you\'re looking for? I can help with colors, outfits, jewelry, or occasion-specific advice.';
  }
}