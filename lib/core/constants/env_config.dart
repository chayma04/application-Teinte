import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment-dependent configuration.
///
/// All secrets and deployment-specific values live here, sourced from `.env`.
/// Never commit real keys — `.env` is in `.gitignore`.
class EnvConfig {
  EnvConfig._();

  // The Groq key lives on the proxy server, never in the app.
  static String get groqBaseUrl => dotenv.env['PROXY_URL'] ?? '';
  static String get groqModel => 'set-by-proxy';

  static bool get isConfigured => groqBaseUrl.isNotEmpty;
}