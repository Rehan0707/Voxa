import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../assistant/application/assistant_controller.dart';
import '../../assistant/domain/assistant_state.dart';
import 'widgets/action_card.dart';
import 'widgets/listening_bars.dart';
import 'widgets/pulse_mic_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(assistantControllerProvider);
    final controller = ref.read(assistantControllerProvider.notifier);
    final isIdle = state.phase == AssistantPhase.idle;

    return Theme(
      data: isIdle ? AppTheme.lightTheme : AppTheme.darkTheme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: !isIdle
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: controller.clearConversation,
                )
              : null,
          actions: [
            if (isIdle)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  child: const Icon(Icons.person_outline, color: Colors.grey),
                ),
              ),
          ],
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: isIdle
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Colors.grey.shade50,
                      AppTheme.primaryGreen.withValues(alpha: 0.05),
                    ],
                  )
                : const RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      Color(0xFF1E293B),
                      Color(0xFF0F172A),
                      Color(0xFF020617),
                    ],
                  ),
          ),
          child: SafeArea(
            child: isIdle
                ? _buildWelcomeState(context, state, controller)
                : _buildInteractionState(context, state, controller),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeState(BuildContext context, AssistantState state,
      AssistantController controller) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Welcome to Voxa AI',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkBg,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your Voice Assistant',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
        const Spacer(),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryGreen.withValues(alpha: 0.2),
                    AppTheme.primaryGreen.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            PulseMicButton(
              phase: state.phase,
              onPressed: controller.toggleRecording,
              size: 200,
            ),
          ],
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _buildInteractionState(BuildContext context, AssistantState state,
      AssistantController controller) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            children: [
              ...state.history.map((entry) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ChatBubble(
                        text: entry.transcript,
                        isUser: true,
                      ),
                      _ChatBubble(
                        text: entry.response,
                        isUser: false,
                      ),
                      if (entry.actionData != null)
                        ActionCard(
                          intent: entry.intent,
                          actionData: entry.actionData!,
                        ),
                    ],
                  )),
              if (state.phase == AssistantPhase.listening || 
                  state.phase == AssistantPhase.thinking)
                _ChatBubble(
                  text: state.transcript,
                  isUser: true,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            children: [
              ListeningBars(isActive: state.phase == AssistantPhase.listening),
              const SizedBox(height: 32),
              PulseMicButton(
                phase: state.phase,
                onPressed: controller.toggleRecording,
                size: 80,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const _ChatBubble({
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.primaryGreen : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          boxShadow: [
            if (!isUser)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : AppTheme.darkBg,
            fontSize: 16,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

