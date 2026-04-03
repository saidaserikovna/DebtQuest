import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import 'glass_card.dart';

class LevelUpPopup extends StatelessWidget {
  final int level;
  final VoidCallback onDismiss;

  const LevelUpPopup({
    super.key,
    required this.level,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      child: InkWell(
        onTap: onDismiss,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: GlassCard(
              radius: 34,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.coinGradient,
                      boxShadow: AppTheme.glow(AppTheme.gold, blur: 32),
                    ),
                    child: const Icon(
                      Icons.rocket_launch_rounded,
                      color: AppTheme.bgDark,
                      size: 52,
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat(reverse: true))
                      .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05), duration: 1200.ms),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('LEVEL UP'),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontSize: 30,
                        ),
                  ).animate().fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(
                      'Commander level {level} reached',
                      values: {'level': level},
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.accent,
                        ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _LevelChip(
                        label: context.tr('+25 Coins'),
                        color: AppTheme.gold,
                      ),
                      _LevelChip(
                        label: context.tr('+10 Health'),
                        color: AppTheme.success,
                      ),
                      _LevelChip(
                        label: context.tr('+12 Energy'),
                        color: AppTheme.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('Tap anywhere to continue'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
          ),
        ),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  final String label;
  final Color color;

  const _LevelChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
