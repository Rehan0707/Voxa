import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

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
      height: 40,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(12, (index) {
              final wave =
                  math.sin((_controller.value * 2 * math.pi) + (index * 0.5));
              final height = widget.isActive ? 12 + ((wave + 1) * 14) : 10.0;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 4,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primaryGreenLight.withOpacity(widget.isActive ? 1.0 : 0.3),
                      AppTheme.primaryGreen.withOpacity(widget.isActive ? 1.0 : 0.3),
                    ],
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

