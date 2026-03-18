import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class VoxaLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isDark;

  const VoxaLogo({
    super.key,
    this.size = 120,
    this.showText = true,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.primaryGreen.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildBar(14, 0.4),
                _buildBar(24, 0.6),
                _buildBar(38, 1.0),
                _buildBar(28, 0.7),
                _buildBar(18, 0.5),
              ],
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 20),
          Text(
            'Voxa AI',
            style: TextStyle(
              fontSize: size * 0.28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppTheme.darkBg,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBar(double heightFactor, double opacity) {
    return Container(
      width: size * 0.05,
      height: size * heightFactor / 100,
      margin: EdgeInsets.symmetric(horizontal: size * 0.015),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryGreenLight.withOpacity(opacity),
            AppTheme.primaryGreen.withOpacity(opacity),
          ],
        ),
      ),
    );
  }
}
