import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../data/backend_api_service.dart';
import '../domain/assistant_state.dart';
import '../domain/conversation_entry.dart';

final backendApiServiceProvider = Provider<BackendApiService>((ref) {
  return BackendApiService();
});

final assistantControllerProvider =
    NotifierProvider<AssistantController, AssistantState>(
      AssistantController.new,
    );

class AssistantController extends Notifier<AssistantState> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerSubscription;
  String? _recordingPath;

  BackendApiService get _apiService => ref.read(backendApiServiceProvider);

  @override
  AssistantState build() {
    _playerSubscription ??= _player.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        state = state.copyWith(phase: AssistantPhase.idle, clearError: true);
      }
    });

    ref.onDispose(() {
      _playerSubscription?.cancel();
      _player.dispose();
      _recorder.dispose();
    });

    return AssistantState.initial();
  }

  String get statusLabel {
    switch (state.phase) {
      case AssistantPhase.listening:
        return 'Listening...';
      case AssistantPhase.thinking:
        return 'Thinking...';
      case AssistantPhase.speaking:
        return 'Speaking...';
      case AssistantPhase.error:
        return 'Something went wrong';
      case AssistantPhase.idle:
        return 'Tap the mic to start';
    }
  }

  Future<void> toggleRecording() async {
    if (state.phase == AssistantPhase.listening) {
      await stopAndProcess();
      return;
    }

    if (state.phase == AssistantPhase.thinking ||
        state.phase == AssistantPhase.speaking) {
      return;
    }

    await startListening();
  }

  // Requests microphone access and starts a short voice capture.
  Future<void> startListening() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        throw const VoxaException('Microphone permission was denied.');
      }

    String path;
    if (kIsWeb) {
      path = 'voxa_${DateTime.now().millisecondsSinceEpoch}.m4a';
    } else {
      final directory = await getTemporaryDirectory();
      path = '${directory.path}/voxa_${DateTime.now().millisecondsSinceEpoch}.m4a';
    }

      await _player.stop();
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      _recordingPath = path;
      state = state.copyWith(
        phase: AssistantPhase.listening,
        transcript: '',
        response: '',
        clearError: true,
      );
    } catch (error) {
      _setError(error);
    }
  }

  // Stops recording, calls STT + GPT + TTS, then plays the spoken response.
  Future<void> stopAndProcess() async {
    try {
      final path = await _recorder.stop() ?? _recordingPath;
      if (path == null) {
        throw const VoxaException('No recording was captured.');
      }

      state = state.copyWith(phase: AssistantPhase.thinking, clearError: true);

      final transcript = await _apiService.transcribeAudio(path);
      if (transcript.trim().isEmpty) {
        throw const VoxaException('I could not understand the recording.');
      }

      final aiReply = await _apiService.generateReply(
        transcript: transcript,
        locale: state.settings.locale,
        history: state.history.take(5).map((e) => e.toJson()).toList(),
      );

      state = state.copyWith(
        phase: AssistantPhase.thinking,
        transcript: transcript,
        response: aiReply.response,
        intent: aiReply.intent,
        mood: aiReply.mood,
        suggestion: aiReply.suggestion,
        actionData: aiReply.actionData,
        clearActionData: aiReply.actionData == null,
      );

      final tts = await _apiService.synthesizeSpeech(
        text: aiReply.response,
        voiceId: state.settings.voiceId,
        locale: state.settings.locale,
      );

      final historyEntry = ConversationEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        transcript: transcript,
        response: aiReply.response,
        intent: aiReply.intent,
        mood: aiReply.mood,
        suggestion: aiReply.suggestion,
        createdAt: DateTime.now(),
        actionData: aiReply.actionData,
      );

      state = state.copyWith(
        phase: AssistantPhase.speaking,
        history: [historyEntry, ...state.history],
      );

      await _player.setUrl(tts.audioUrl);
      // Ensure speaking phase is set before playing
      await Future.delayed(const Duration(milliseconds: 100));
      await _player.play();
    } catch (error) {
      _setError(error);
    }
  }

  Future<void> replayLastResponse() async {
    if (state.response.isEmpty) {
      return;
    }

    try {
      state = state.copyWith(phase: AssistantPhase.speaking, clearError: true);
      final tts = await _apiService.synthesizeSpeech(
        text: state.response,
        voiceId: state.settings.voiceId,
        locale: state.settings.locale,
      );
      await _player.setUrl(tts.audioUrl);
      await _player.play();
    } catch (error) {
      _setError(error);
    }
  }

  void updateVoice(String voiceId) {
    state = state.copyWith(
      settings: state.settings.copyWith(voiceId: voiceId),
    );
  }

  void updateLocale(String locale) {
    state = state.copyWith(
      settings: state.settings.copyWith(locale: locale),
    );
  }

  void clearConversation() {
    state = state.copyWith(
      phase: AssistantPhase.idle,
      transcript: '',
      response: '',
      intent: 'Ready',
      mood: 'Neutral',
      suggestion: 'Try: "Plan a study break for me."',
      clearError: true,
    );
  }

  void _setError(Object error) {
    state = state.copyWith(
      phase: AssistantPhase.error,
      errorMessage: error is VoxaException ? error.message : error.toString(),
    );
  }

}

class VoxaException implements Exception {
  const VoxaException(this.message);

  final String message;
}
