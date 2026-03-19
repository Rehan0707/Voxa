import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';

class AiReplyPayload {
  const AiReplyPayload({
    required this.response,
    required this.intent,
    required this.mood,
    required this.suggestion,
    this.actionData,
  });

  final String response;
  final String intent;
  final String mood;
  final String suggestion;
  final Map<String, dynamic>? actionData;

  factory AiReplyPayload.fromJson(Map<String, dynamic> json) {
    return AiReplyPayload(
      response: json['response'] as String? ?? '',
      intent: json['intent'] as String? ?? 'General',
      mood: json['mood'] as String? ?? 'Neutral',
      suggestion: json['suggestion'] as String? ?? 'Take the next best step.',
      actionData: json['actionData'] as Map<String, dynamic>?,
    );
  }
}

class TtsPayload {
  const TtsPayload({
    required this.audioUrl,
  });

  final String audioUrl;

  factory TtsPayload.fromJson(Map<String, dynamic> json) {
    return TtsPayload(audioUrl: json['audioUrl'] as String? ?? '');
  }
}

class BackendApiService {
  BackendApiService({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConstants.backendBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<String> transcribeAudio(String filePath) async {
    final request = http.MultipartRequest('POST', _uri('/speech-to-text'));
    if (kIsWeb && filePath.startsWith('blob:')) {
      final response = await http.get(Uri.parse(filePath));
      request.files.add(
        http.MultipartFile.fromBytes(
          'audio',
          response.bodyBytes,
          filename: 'voxa_capture.m4a',
        ),
      );
    } else {
      request.files.add(await http.MultipartFile.fromPath('audio', filePath));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 400) {
      throw Exception(_readError(response.body));
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return payload['transcript'] as String? ?? '';
  }

  Future<AiReplyPayload> generateReply({
    required String transcript,
    required String locale,
    List<Map<String, dynamic>> history = const [],
  }) async {
    final response = await _client.post(
      _uri('/ai-response'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'transcript': transcript,
        'locale': locale,
        'history': history,
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception(_readError(response.body));
    }

    return AiReplyPayload.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<TtsPayload> synthesizeSpeech({
    required String text,
    required String voiceId,
    required String locale,
  }) async {
    final response = await _client.post(
      _uri('/text-to-speech'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'text': text,
        'voiceId': voiceId,
        'locale': locale,
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception(_readError(response.body));
    }

    return TtsPayload.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  String _readError(String body) {
    try {
      final payload = jsonDecode(body) as Map<String, dynamic>;
      return payload['error'] as String? ?? 'Unexpected server error.';
    } catch (_) {
      return 'Unexpected server error.';
    }
  }
}
