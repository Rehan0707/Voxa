import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../assistant/application/assistant_controller.dart';
import '../../assistant/domain/assistant_state.dart';
import '../../history/presentation/history_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import 'widgets/listening_bars.dart';
import 'widgets/pulse_mic_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(assistantControllerProvider);
    final controller = ref.read(assistantControllerProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              AppConstants.tagline,
              style: TextStyle(fontSize: 12, color: Color(0xFF94A0B4)),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E15),
              Color(0xFF05070A),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            children: [
              _StatusCard(
                status: controller.statusLabel,
                phase: state.phase,
              ),
              const SizedBox(height: 28),
              Center(
                child: Column(
                  children: [
                    PulseMicButton(
                      phase: state.phase,
                      onPressed: controller.toggleRecording,
                    ),
                    const SizedBox(height: 22),
                    ListeningBars(
                      isActive: state.phase == AssistantPhase.listening,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _interactionHint(state.phase),
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF90A0B5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  Chip(label: Text('Mood: ${state.mood}')),
                  Chip(label: Text('Intent: ${state.intent}')),
                  Chip(
                    label: Text(
                      state.phase == AssistantPhase.speaking
                          ? 'Audio playing'
                          : 'Playback ready',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _ConversationCard(
                title: 'You said',
                value: state.transcript.isEmpty
                    ? 'Say something naturally. Voxa will transcribe it here in real time after capture.'
                    : state.transcript,
              ),
              const SizedBox(height: 16),
              _ConversationCard(
                title: 'Voxa replied',
                value: state.response.isEmpty
                    ? 'Your AI response will appear here, then play automatically using Murf voice output.'
                    : state.response,
                trailing: IconButton(
                  onPressed:
                      state.response.isEmpty ? null : controller.replayLastResponse,
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Smart suggestion',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8FA1B7),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.suggestion,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: const [
                          _QuickActionChip(label: 'Food ideas'),
                          _QuickActionChip(label: 'Study mode'),
                          _QuickActionChip(label: 'Relaxation'),
                          _QuickActionChip(label: 'Cab booking'),
                          _QuickActionChip(label: 'Reminder'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: const Color(0xFF39161C),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      state.errorMessage!,
                      style: const TextStyle(color: Color(0xFFFFBDC8)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: controller.clearConversation,
                child: const Text('Clear current conversation'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _interactionHint(AssistantPhase phase) {
    switch (phase) {
      case AssistantPhase.listening:
        return 'Tap again when you finish speaking';
      case AssistantPhase.thinking:
        return 'Voxa is analyzing your intent and mood';
      case AssistantPhase.speaking:
        return 'Voice response is playing';
      case AssistantPhase.error:
        return 'Try another recording';
      case AssistantPhase.idle:
        return 'Tap once to speak';
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.status,
    required this.phase,
  });

  final String status;
  final AssistantPhase phase;

  @override
  Widget build(BuildContext context) {
    final color = switch (phase) {
      AssistantPhase.listening => const Color(0xFF8BE9FD),
      AssistantPhase.thinking => const Color(0xFFFFD479),
      AssistantPhase.speaking => const Color(0xFF92F6B4),
      AssistantPhase.error => const Color(0xFFFF9BA7),
      AssistantPhase.idle => const Color(0xFF7E8CA1),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                status,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.title,
    required this.value,
    this.trailing,
  });

  final String title;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8FA1B7),
                  ),
                ),
                const Spacer(),
                // ignore: use_null_aware_elements
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 17, height: 1.55),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161C28),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Text(label),
    );
  }
}
