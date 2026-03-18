import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../assistant/domain/assistant_state.dart';
import '../../../../core/theme/app_theme.dart';

class PulseMicButton extends StatefulWidget {
  const PulseMicButton({
    super.key,
    required this.phase,
    required this.onPressed,
    this.size = 140,
  });

  final AssistantPhase phase;
  final VoidCallback onPressed;
  final double size;

  @override
  State<PulseMicButton> createState() => _PulseMicButtonState();
}

class _PulseMicButtonState extends State<PulseMicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _isActive => widget.phase == AssistantPhase.listening;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.phase == AssistantPhase.thinking;

    return GestureDetector(
      onTap: isLocked ? null : widget.onPressed,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final pulse = math.sin(_controller.value * 2 * math.pi).abs();
          final scale = _isActive ? 1.0 + (pulse * 0.1) : 1.0;
          final glow = _isActive ? 0.4 + (pulse * 0.4) : 0.2;

          return Transform.scale(
            scale: scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withOpacity(glow),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryGreenLight,
                    AppTheme.primaryGreen,
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  widget.phase == AssistantPhase.listening
                      ? Icons.stop_rounded
                      : Icons.mic_rounded,
                  color: Colors.white,
                  size: widget.size * 0.4,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

