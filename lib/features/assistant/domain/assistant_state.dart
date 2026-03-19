import 'conversation_entry.dart';

enum AssistantPhase {
  idle,
  listening,
  thinking,
  speaking,
  error,
}

class AssistantSettings {
  const AssistantSettings({
    required this.voiceId,
    required this.locale,
  });

  final String voiceId;
  final String locale;

  AssistantSettings copyWith({
    String? voiceId,
    String? locale,
  }) {
    return AssistantSettings(
      voiceId: voiceId ?? this.voiceId,
      locale: locale ?? this.locale,
    );
  }
}

class AssistantState {
  const AssistantState({
    required this.phase,
    required this.transcript,
    required this.response,
    required this.intent,
    required this.mood,
    required this.suggestion,
    required this.settings,
    required this.history,
    this.errorMessage,
    this.actionData,
  });

  factory AssistantState.initial() {
    return const AssistantState(
      phase: AssistantPhase.idle,
      transcript: '',
      response: '',
      intent: 'Ready',
      mood: 'Neutral',
      suggestion: 'Try: "Plan a study break for me."',
      settings: AssistantSettings(
        voiceId: 'en-US-ken',
        locale: 'en-US',
      ),
      history: [],
    );
  }

  final AssistantPhase phase;
  final String transcript;
  final String response;
  final String intent;
  final String mood;
  final String suggestion;
  final AssistantSettings settings;
  final List<ConversationEntry> history;
  final String? errorMessage;
  final Map<String, dynamic>? actionData;

  bool get isBusy =>
      phase == AssistantPhase.listening ||
      phase == AssistantPhase.thinking ||
      phase == AssistantPhase.speaking;

  AssistantState copyWith({
    AssistantPhase? phase,
    String? transcript,
    String? response,
    String? intent,
    String? mood,
    String? suggestion,
    AssistantSettings? settings,
    List<ConversationEntry>? history,
    String? errorMessage,
    Map<String, dynamic>? actionData,
    bool clearError = false,
    bool clearActionData = false,
  }) {
    return AssistantState(
      phase: phase ?? this.phase,
      transcript: transcript ?? this.transcript,
      response: response ?? this.response,
      intent: intent ?? this.intent,
      mood: mood ?? this.mood,
      suggestion: suggestion ?? this.suggestion,
      settings: settings ?? this.settings,
      history: history ?? this.history,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      actionData: clearActionData ? null : actionData ?? this.actionData,
    );
  }
}
