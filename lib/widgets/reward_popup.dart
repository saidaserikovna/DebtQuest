import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../game/game_content.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import 'glass_card.dart';

class RewardPopup extends StatelessWidget {
  final RewardPacket reward;
  final VoidCallback onDismiss;

  const RewardPopup({
    super.key,
    required this.reward,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final accent = switch (reward.tone) {
      RewardTone.success => AppTheme.success,
      RewardTone.warning => AppTheme.gold,
      RewardTone.epic => AppTheme.primaryEnd,
      RewardTone.danger => AppTheme.warning,
      RewardTone.info => AppTheme.accent,
    };

    return Material(
      color: Colors.black.withValues(alpha: 0.64),
      child: InkWell(
        onTap: onDismiss,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: GlassCard(
              radius: 32,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [accent, accent.withValues(alpha: 0.55)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: AppTheme.glow(accent, blur: 30),
                    ),
                    child: Icon(reward.icon, color: Colors.white, size: 40),
                  )
                      .animate(onPlay: (controller) => controller.forward(from: 0))
                      .scale(duration: 500.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 18),
                  Text(
                    context.tr(reward.title),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(reward.message),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ).animate().fadeIn(delay: 150.ms, duration: 350.ms),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (reward.xp > 0)
                        _RewardChip(
                          label: '+${reward.xp} XP',
                          color: AppTheme.accent,
                        ),
                      if (reward.coins > 0)
                        _RewardChip(
                          label: context.tr(
                            '+{count} Coins',
                            values: {'count': reward.coins},
                          ),
                          color: AppTheme.gold,
                        ),
                      if (reward.unlockLabel != null)
                        _RewardChip(
                          label: context.tr(reward.unlockLabel!),
                          color: accent,
                        ),
                    ],
                  ).animate().fadeIn(delay: 250.ms),
                  const SizedBox(height: 16),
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

class _RewardChip extends StatelessWidget {
  final String label;
  final Color color;

  const _RewardChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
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
