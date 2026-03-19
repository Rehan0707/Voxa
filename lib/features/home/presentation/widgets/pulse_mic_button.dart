import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../assistant/domain/assistant_state.dart';

class PulseMicButton extends StatefulWidget {
  const PulseMicButton({
    super.key,
    required this.phase,
    required this.onPressed,
    this.size = 160.0,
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

  bool get _isActive => widget.phase != AssistantPhase.idle;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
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
          final scale = _isActive ? 1.0 + (pulse * 0.08) : 1.0;
          final glow = _isActive ? 0.30 + (pulse * 0.22) : 0.14;

          return Transform.scale(
            scale: scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8BE9FD).withValues(alpha: glow),
                    blurRadius: 40,
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFB2F1FF).withValues(alpha: 0.95),
                const Color(0xFF7FAEFF).withValues(alpha: 0.92),
                const Color(0xFF4C68FF).withValues(alpha: 0.88),
              ],
            ),
          ),
          child: Icon(
            widget.phase == AssistantPhase.listening ? Icons.stop_rounded : Icons.mic,
            color: const Color(0xFF03131D),
            size: widget.size * 0.35,
          ),
        ),
      ),
    );
  }
}
