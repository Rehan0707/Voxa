class AppConstants {
  static const appName = 'Voxa';
  static const tagline = 'Your Voice. Your AI.';
  static const backendBaseUrl = String.fromEnvironment(
    'VOXA_API_BASE_URL',
    defaultValue: 'http://localhost:4000',
  );
}

class VoiceOption {
  const VoiceOption({
    required this.id,
    required this.label,
    required this.style,
  });

  final String id;
  final String label;
  final String style;
}

class LanguageOption {
  const LanguageOption({
    required this.code,
    required this.label,
  });

  final String code;
  final String label;
}

const voiceOptions = <VoiceOption>[
  VoiceOption(id: 'en-US-ken', label: 'Ken (Natural)', style: 'Conversation'),
  VoiceOption(id: 'en-US-river', label: 'River (Natural)', style: 'Conversation'),
  VoiceOption(id: 'en-US-amara', label: 'Amara (Natural)', style: 'Conversation'),
];

const languageOptions = <LanguageOption>[
  LanguageOption(code: 'en-US', label: 'English (US)'),
  LanguageOption(code: 'en-UK', label: 'English (UK)'),
  LanguageOption(code: 'hi-IN', label: 'Hindi (India)'),
];
