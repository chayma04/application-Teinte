class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'Teinte';
  static const String appTagline = 'Your AI-Powered Style Advisor';
  static const String appVersion = '1.0.0';

  // Face detection
  static const double minFaceSize = 0.15;
  static const int detectionIntervalMs = 500;

  // Skin tone extraction
  static const int kMeansClusters = 5;
  static const int kMeansIterations = 20;
  static const int sampleWidth = 100;
  static const int sampleHeight = 100;

  // Seasonal color categories
  static const Map<String, List<String>> seasonalColors = {
    'spring': [
      'coral', 'peach', 'golden yellow', 'warm red', 'navy',
      'cream', 'camel', 'aqua', 'bright green', 'warm pink',
    ],
    'summer': [
      'mauve', 'rose', 'lavender', 'soft blue', 'powder blue',
      'plum', 'burgundy', 'taupe', 'gray', 'mint',
    ],
    'autumn': [
      'rust', 'olive', 'mustard', 'burnt orange', 'teal',
      'cream', 'brown', 'warm red', 'forest green', 'gold',
    ],
    'winter': [
      'black', 'white', 'red', 'emerald', 'royal blue',
      'hot pink', 'silver', 'charcoal', 'cobalt', 'magenta',
    ],
  };

  // Jewelry recommendations by undertone
  static const Map<String, Map<String, List<String>>> jewelryByUndertone = {
    'warm': {
      'metals': ['gold', 'rose gold', 'brass', 'copper'],
      'stones': ['amber', 'coral', 'turquoise', 'citrine', 'topaz'],
      'styles': ['earthy', 'bohemian', 'organic shapes'],
    },
    'cool': {
      'metals': ['silver', 'platinum', 'white gold', 'palladium'],
      'stones': ['sapphire', 'amethyst', 'pearl', 'ruby', 'aquamarine'],
      'styles': ['sleek', 'geometric', 'crystal-focused'],
    },
    'neutral': {
      'metals': ['rose gold', 'mixed metals', 'brushed gold', 'matte silver'],
      'stones': ['moonstone', 'opalexanderite', 'tanzanite', 'morganite'],
      'styles': ['versatile', 'mixed textures', 'minimalist'],
    },
  };

  // Skin flags display info
  static const Map<String, String> skinFlagDescriptions = {
    'mild_redness': 'Some visible redness detected',
    'acne': 'Some blemishes visible',
    'dark_circles': 'Dark circles under eyes',
    'dryness': 'Some dryness or texture visible',
    'uneven_tone': 'Slight unevenness in skin tone',
  };

  // Privacy
  static const String privacyPolicyUrl = 'https://teinte.app/privacy';
  static const String termsOfServiceUrl = 'https://teinte.app/terms';

  // Storage keys
  static const String lastAnalysisKey = 'last_analysis';
  static const String userPreferencesKey = 'user_preferences';
  static const String onboardingCompleteKey = 'onboarding_complete';

  // Occasion rules — which colors to emphasize from the user's palette
  // Each rule: prefer muted/neutral, richest/saturated, soft/romantic, or professional
  static const Map<String, List<String>> occasionColorPreferences = {
    'work': [
      'navy', 'cream', 'taupe', 'gray', 'soft blue', 'charcoal',
      'olive', 'brown', 'camel', 'powder blue', 'mauve', 'silver',
    ],
    'interview': [
      'navy', 'charcoal', 'cream', 'silver', 'taupe', 'soft blue',
      'white', 'gray', 'plum', 'royal blue',
    ],
    'date': [
      'coral', 'burgundy', 'hot pink', 'emerald', 'ruby', 'red',
      'warm red', 'mauve', 'rose', 'gold', 'lavender', 'magenta',
    ],
    'wedding': [
      'lavender', 'rose', 'mauve', 'soft blue', 'cream', 'gold',
      'peach', 'powder blue', 'pearl', 'plum',
    ],
    'everyday': [
      'coral', 'peach', 'aqua', 'warm pink', 'rust', 'mustard',
      'rose', 'mint', 'warm red', 'teal', 'forest green', 'gold',
    ],
  };

  // Occasion style note prompts (sent to Groq)
  static const Map<String, String> occasionPrompts = {
    'work': 'Suggest a brief professional outfit tip using the user\'s palette colors. One sentence, encouraging tone.',
    'interview': 'Suggest a brief interview outfit tip using the user\'s palette colors. One sentence, confidence-building tone.',
    'date': 'Suggest a brief date night outfit tip using the user\'s palette colors. One sentence, warm and stylish tone.',
    'wedding': 'Suggest a brief wedding-guest outfit tip using the user\'s palette colors. One sentence, elegant tone.',
    'everyday': 'Suggest a brief casual everyday outfit tip using the user\'s palette colors. One sentence, relaxed tone.',
  };

  static const List<String> occasions = [
    'everyday',
    'work',
    'interview',
    'date',
    'wedding',
  ];
}
