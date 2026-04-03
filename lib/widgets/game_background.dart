import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class GameBackground extends StatelessWidget {
  final Widget child;

  const GameBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppTheme.backdropGradient),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            left: -60,
            child: _GlowOrb(
              size: 220,
              color: AppTheme.primaryStart.withValues(alpha: 0.28),
            ),
          ),
          Positioned(
            top: 120,
            right: -70,
            child: _GlowOrb(
              size: 180,
              color: AppTheme.accent.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: -90,
            left: 40,
            child: _GlowOrb(
              size: 260,
              color: AppTheme.primaryEnd.withValues(alpha: 0.24),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.02),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.14),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}
