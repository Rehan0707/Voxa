class ConversationEntry {
  const ConversationEntry({
    required this.id,
    required this.transcript,
    required this.response,
    required this.intent,
    required this.mood,
    required this.suggestion,
    required this.createdAt,
    this.actionData,
  });

  final String id;
  final String transcript;
  final String response;
  final String intent;
  final String mood;
  final String suggestion;
  final DateTime createdAt;
  final Map<String, dynamic>? actionData;

  Map<String, dynamic> toJson() => {
        'transcript': transcript,
        'response': response,
      };
}
