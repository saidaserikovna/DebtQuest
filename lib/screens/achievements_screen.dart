import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/game_content.dart';
import '../providers/game_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Badges'))),
        body: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            itemCount: achievementCatalog.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final achievement = achievementCatalog[index];
              final unlocked = gp.isAchievementUnlocked(achievement.key);
              final progress = gp.achievementProgress(achievement.key);
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: unlocked
                        ? [
                            achievement.color.withValues(alpha: 0.85),
                            achievement.color.withValues(alpha: 0.38),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.05),
                            Colors.white.withValues(alpha: 0.02),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: unlocked
                        ? Colors.white.withValues(alpha: 0.6)
                        : Colors.white.withValues(alpha: 0.08),
                  ),
                  boxShadow: unlocked ? AppTheme.glow(achievement.color, blur: 22) : const [],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: unlocked
                              ? Colors.white.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          achievement.icon,
                          color: unlocked ? Colors.white : AppTheme.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        context.tr(achievement.title),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr(achievement.description),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: unlocked
                                  ? Colors.white.withValues(alpha: 0.86)
                                  : AppTheme.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: progress.clamp(0, 1),
                        minHeight: 8,
                        color: unlocked ? Colors.white : achievement.color,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        unlocked
                            ? context.tr(
                                'Unlocked • {reward}',
                                values: {'reward': context.tr(achievement.reward)},
                              )
                            : context.tr(
                                '{progress} • {reward}',
                                values: {
                                  'progress': context.trDynamic(
                                    gp.achievementProgressLabel(achievement.key),
                                  ),
                                  'reward': context.tr(achievement.reward),
                                },
                              ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: unlocked ? Colors.white : AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
