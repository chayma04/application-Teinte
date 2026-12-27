import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:teinte/core/constants/env_config.dart';
import 'package:teinte/core/errors/app_exception.dart';

class GroqApiService {
  GroqApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Generate personalized style advice from structured analysis data
  Future<String> generateAdvice({
    required String undertone,
    required String depth,
    required String season,
    required List<String> skinFlags,
    String? stylePreference,
    String? genderPresentation,
  }) async {
    if (!EnvConfig.isConfigured) {
      throw const ApiException(
        message: 'Groq API key not configured',
        code: 'MISSING_API_KEY',
      );
    }

    final prompt = _buildAdvicePrompt(
      undertone: undertone,
      depth: depth,
      season: season,
      skinFlags: skinFlags,
      stylePreference: stylePreference,
      genderPresentation: genderPresentation,
    );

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
              'content': _systemPrompt,
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'temperature': 0.7,
          'max_tokens': 1500,
        }),
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        String apiMessage = 'Failed to generate advice';
        try {
          final err = jsonDecode(response.body);
          final msg = err['error']?['message'];
          if (msg is String && msg.isNotEmpty) apiMessage = msg;
        } catch (_) {}
        throw ApiException(
          message: 'Groq error (${response.statusCode}): $apiMessage',
          statusCode: response.statusCode,
          code: 'GROQ_API_ERROR',
        );
      }

      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } on TimeoutException catch (e) {
      throw ApiException(
        message: 'The request timed out. Please try again.',
        code: 'TIMEOUT',
        originalError: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
        originalError: e,
      );
    }
  }

  String _buildAdvicePrompt({
    required String undertone,
    required String depth,
    required String season,
    required List<String> skinFlags,
    String? stylePreference,
    String? genderPresentation,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('Generate personalized style advice for someone with:');
    buffer.writeln('- Skin undertone: $undertone');
    buffer.writeln('- Skin depth: $depth');
    buffer.writeln('- Color season: $season');
    buffer.writeln('- Style preference: ${stylePreference ?? "not specified"}');
    buffer.writeln('- Gender presentation: ${genderPresentation ?? "not specified"}');

    if (skinFlags.isNotEmpty) {
      buffer.writeln('- Visible skin observations: ${skinFlags.join(", ")}');
    }

    buffer.writeln();
    buffer.writeln('Please provide:');
    buffer.writeln('1. **Colors to Wear** — 5-7 specific color recommendations with brief explanations');
    buffer.writeln('2. **Colors to Avoid** — 3-5 colors with reasoning');
    buffer.writeln('3. **Clothing Style Suggestions** — 3-4 style directions that complement their coloring');
    buffer.writeln('4. **Jewelry Recommendations** — metal tones, gemstone suggestions, and styles');
    buffer.writeln('5. **Skincare Tips** — gentle, practical tips based on any visible skin observations');

    buffer.writeln();
    buffer.writeln('Keep the tone friendly, encouraging, and informative. Format with clear headings and bullet points. Do not make medical claims — frame skin observations as general observations.');

    return buffer.toString();
  }

  static const String _systemPrompt = '''
You are Teinte, a friendly and knowledgeable AI-powered style advisor. You help people discover which colors, clothing styles, and jewelry complement their unique skin tone and undertone.

IMPORTANT GUIDELINES:
- You are NOT a medical professional. Never diagnose conditions or prescribe treatments.
- Frame any skin observations as general observations, not diagnoses.
- Keep advice practical, accessible, and encouraging.
- Use seasonal color analysis (Spring/Summer/Autumn/Winter) as the foundation.
- Consider cultural sensitivity in recommendations.
- Format responses with clear headings and bullet points for readability.
- Be specific about colors (e.g., "emerald green" instead of just "green").
''';
}