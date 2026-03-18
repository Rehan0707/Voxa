import 'dart:math' as math;

import 'package:flutter/material.dart';

class ListeningBars extends StatefulWidget {
  const ListeningBars({
    super.key,
    required this.isActive,
  });

  final bool isActive;

  @override
  State<ListeningBars> createState() => _ListeningBarsState();
}

class _ListeningBarsState extends State<ListeningBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant ListeningBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final wave =
                  math.sin((_controller.value * 2 * math.pi) + (index * 0.7));
              final height = widget.isActive ? 10 + ((wave + 1) * 10) : 10.0;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 6,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Color.lerp(
                    const Color(0xFF5D6B7C),
                    const Color(0xFF8BE9FD),
                    widget.isActive ? 0.9 : 0.2,
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
