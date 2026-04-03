import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../game/game_content.dart';
import '../providers/game_provider.dart';
import '../services/auth_service.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';
import '../widgets/level_up_popup.dart';
import '../widgets/logo_widget.dart';
import '../widgets/reward_popup.dart';
import '../widgets/stat_bar.dart';
import 'achievements_screen.dart';
import 'add_expense_screen.dart';
import 'debt_screen.dart';
import 'goals_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'wardrobe_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final user = gp.user;

    if (gp.isInitializing) {
      return const _StateScaffold(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (gp.initializationError != null) {
      return _StateScaffold(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sync_problem_rounded,
                      color: AppTheme.warning,
                      size: 56,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      context.tr('Game Sync Issue'),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr(gp.initializationError!),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        final authUser = AuthService().currentUser;
                        if (authUser == null) return;
                        context.read<GameProvider>().initializeSession(
                              authUser.uid,
                              authUser.email ?? '',
                            );
                      },
                      child: Text(context.tr('Try Again')),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => AuthService().signOut(),
                      child: Text(context.tr('Sign Out')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (user == null) {
      return const _StateScaffold(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      children: [
        GameBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            bottomNavigationBar: _HomeDock(
              onAddExpense: () => _open(context, const AddExpenseScreen()),
              onDebts: () => _open(context, const DebtScreen()),
              onGoals: () => _open(context, const GoalsScreen()),
              onWardrobe: () => _open(context, const WardrobeScreen()),
              onHall: () => _open(context, const AchievementsScreen()),
            ),
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        Row(
                          children: [
                            const LogoWidget(size: 56),
                            const Spacer(),
                            _TopPill(
                              icon: Icons.auto_awesome_rounded,
                              label: context.tr(
                                'Level {level}',
                                values: {'level': user.level},
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              onPressed: () => _open(context, const SettingsScreen()),
                              icon: const Icon(Icons.settings_rounded),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              onPressed: () => AuthService().signOut(),
                              icon: const Icon(Icons.logout_rounded),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 300.ms),
                        const SizedBox(height: 20),
                        _HeroPanel(user: user).animate().fadeIn(delay: 120.ms),
                        const SizedBox(height: 18),
                        _RaidBoard(user: user).animate().fadeIn(delay: 220.ms),
                        const SizedBox(height: 14),
                        _MissionStrip(missions: gp.missions).animate().fadeIn(delay: 280.ms),
                        const SizedBox(height: 12),
                        _QuickActionGrid(
                          onAddExpense: () => _open(context, const AddExpenseScreen()),
                          onDebts: () => _open(context, const DebtScreen()),
                          onGoals: () => _open(context, const GoalsScreen()),
                          onWardrobe: () => _open(context, const WardrobeScreen()),
                          onAchievements: () => _open(context, const AchievementsScreen()),
                          onStats: () => _open(context, const StatsScreen()),
                        ).animate().fadeIn(delay: 360.ms),
                        const SizedBox(height: 14),
                        _MissionList(missions: gp.missions).animate().fadeIn(delay: 440.ms),
                        const SizedBox(height: 14),
                        _SkinShowcase(
                          equippedSkinId: user.equippedSkin,
                          unlockedSkins: user.unlockedSkins,
                          onOpenWardrobe: () => _open(context, const WardrobeScreen()),
                        ).animate().fadeIn(delay: 520.ms),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _SummaryCard(
                                title: context.tr('Debt left'),
                                value:
                                    '\$${gp.totalDebtOutstanding.toStringAsFixed(0)}',
                                subtitle: context.tr(
                                  '{count} active debts',
                                  values: {'count': gp.unpaidDebts.length},
                                ),
                                color: AppTheme.warning,
                                icon: Icons.gavel_rounded,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SummaryCard(
                                title: context.tr('Savings built'),
                                value:
                                    '\$${gp.totalGoalSaved.toStringAsFixed(0)}',
                                subtitle: context.tr(
                                  '{count} active goals',
                                  values: {'count': gp.activeGoals.length},
                                ),
                                color: AppTheme.accent,
                                icon: Icons.savings_rounded,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 600.ms),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (gp.showLevelUp)
          LevelUpPopup(level: user.level, onDismiss: gp.dismissLevelUp),
        if (gp.showReward && gp.activeReward != null)
          RewardPopup(reward: gp.activeReward!, onDismiss: gp.dismissReward),
      ],
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _StateScaffold extends StatelessWidget {
  final Widget child;

  const _StateScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: child),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  final dynamic user;

  const _HeroPanel({required this.user});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final overBudget = user.todaySpent > user.dailyLimit;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      radius: 32,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 520;
              final avatar = AvatarWidget(
                state: user.avatarState,
                avatar: gp.currentAvatar,
                skin: gp.currentSkin,
                portraitUrl: user.profileImageUrl,
                size: wide ? 250 : 220,
              );
              final stats = Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${context.tr(gp.currentAvatar.name)} / ${context.tr(gp.currentSkin.name)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(gp.currentAvatar.description),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 14),
                    StatBar(
                      label: context.tr('XP'),
                      percent: user.xpProgress,
                      color: AppTheme.accent,
                      trailingText: '${user.xp}/${user.xpForNextLevel}',
                    ),
                    const SizedBox(height: 12),
                    StatBar(
                      label: context.tr('Health'),
                      percent: user.health / 100,
                      color: user.health > 45 ? AppTheme.success : AppTheme.warning,
                      trailingText: '${user.health}/100',
                    ),
                    const SizedBox(height: 12),
                    StatBar(
                      label: context.tr('Energy'),
                      percent: user.energy / 100,
                      color: AppTheme.gold,
                      trailingText: '${user.energy}/100',
                    ),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  children: [
                    avatar,
                    const SizedBox(width: 24),
                    stats,
                  ],
                );
              }

              return Column(
                children: [
                  avatar,
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, child: stats),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _VitalChip(
                  label: context.tr('Coins'),
                  value: '${user.coins}',
                  color: AppTheme.gold,
                  icon: Icons.monetization_on_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _VitalChip(
                  label: context.tr('Streak'),
                  value: '${user.streak}d',
                  color: AppTheme.warning,
                  icon: Icons.local_fire_department_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _VitalChip(
                  label: context.tr('Spent'),
                  value: '\$${user.todaySpent.toStringAsFixed(0)}',
                  color: overBudget ? AppTheme.warning : AppTheme.accent,
                  icon: Icons.shopping_bag_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RaidBoard extends StatelessWidget {
  final dynamic user;

  const _RaidBoard({required this.user});

  @override
  Widget build(BuildContext context) {
    final overBudget = user.todaySpent > user.dailyLimit;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                context.tr('Today\'s Path'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: (overBudget ? AppTheme.warning : AppTheme.success)
                      .withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.tr(overBudget ? 'Over budget' : 'On track'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          StatBar(
            label: context.tr('Budget Shield'),
            percent: user.dailyLimit == 0 ? 0 : user.todaySpent / user.dailyLimit,
            color: overBudget ? AppTheme.warning : AppTheme.success,
            trailingText:
                '\$${user.todaySpent.toStringAsFixed(0)} / \$${user.dailyLimit.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniInfo(
                  icon: Icons.trending_up_rounded,
                  title: context.tr('Best streak'),
                  value: '${user.bestStreak}d',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniInfo(
                  icon: Icons.favorite_rounded,
                  title: context.tr('Mood state'),
                  value: context.trDynamic(user.avatarState).toUpperCase(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MissionStrip extends StatelessWidget {
  final List<MissionProgress> missions;

  const _MissionStrip({required this.missions});

  @override
  Widget build(BuildContext context) {
    final completed = missions.where((mission) => mission.isCompleted).length;
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: context.tr('Ready Rewards'),
            value: '$completed',
            subtitle: context.tr('missions complete'),
            color: AppTheme.success,
            icon: Icons.card_giftcard_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: context.tr('Daily path'),
            value: '${missions.length}',
            subtitle: context.tr('daily objectives'),
            color: AppTheme.accent,
            icon: Icons.map_rounded,
          ),
        ),
      ],
    );
  }
}

class _QuickActionGrid extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onDebts;
  final VoidCallback onGoals;
  final VoidCallback onWardrobe;
  final VoidCallback onAchievements;
  final VoidCallback onStats;

  const _QuickActionGrid({
    required this.onAddExpense,
    required this.onDebts,
    required this.onGoals,
    required this.onWardrobe,
    required this.onAchievements,
    required this.onStats,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.22,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _ActionCard(
          icon: Icons.add_box_rounded,
          title: context.tr('Log Spend'),
          subtitle: context.tr('Start today\'s run'),
          color: AppTheme.primaryStart,
          onTap: onAddExpense,
        ),
        _ActionCard(
          icon: Icons.gavel_rounded,
          title: context.tr('Debt Rescue'),
          subtitle: context.tr('Pay debt and earn XP'),
          color: AppTheme.warning,
          onTap: onDebts,
        ),
        _ActionCard(
          icon: Icons.savings_rounded,
          title: context.tr('Savings Quest'),
          subtitle: context.tr('Grow your next reward'),
          color: AppTheme.accent,
          onTap: onGoals,
        ),
        _ActionCard(
          icon: Icons.checkroom_rounded,
          title: context.tr('Hero Studio'),
          subtitle: context.tr('Switch hero, skin, and real portrait'),
          color: AppTheme.primaryEnd,
          onTap: onWardrobe,
        ),
        _ActionCard(
          icon: Icons.workspace_premium_rounded,
          title: context.tr('Badges'),
          subtitle: context.tr('See what you unlocked'),
          color: AppTheme.gold,
          onTap: onAchievements,
        ),
        _ActionCard(
          icon: Icons.insights_rounded,
          title: context.tr('Progress'),
          subtitle: context.tr('See streaks and money growth'),
          color: AppTheme.success,
          onTap: onStats,
        ),
      ],
    );
  }
}

class _MissionList extends StatelessWidget {
  final List<MissionProgress> missions;

  const _MissionList({required this.missions});

  @override
  Widget build(BuildContext context) {
    final gp = context.read<GameProvider>();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Your Daily Path'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          for (final mission in missions) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: mission.definition.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(mission.definition.icon, color: mission.definition.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr(mission.definition.title),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr(mission.definition.description),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      mission.isClaimed
                          ? _StatusBadge(
                              label: context.tr('Claimed'),
                              color: AppTheme.accent,
                            )
                          : mission.isCompleted
                              ? FilledButton(
                                  onPressed: () => gp.claimMission(mission.definition.key),
                                  child: Text(context.tr('Claim')),
                                )
                              : _StatusBadge(
                                  label: context.trDynamic(mission.progressLabel),
                                  color: mission.definition.color,
                                ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StatBar(
                    label: context.tr('Mission'),
                    percent: mission.progress,
                    color: mission.definition.color,
                    trailingText: context.tr(mission.definition.rewardLabel),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SkinShowcase extends StatelessWidget {
  final String equippedSkinId;
  final List<String> unlockedSkins;
  final VoidCallback onOpenWardrobe;

  const _SkinShowcase({
    required this.equippedSkinId,
    required this.unlockedSkins,
    required this.onOpenWardrobe,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                context.tr('Style Rewards'),
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const Spacer(),
              TextButton(
                onPressed: onOpenWardrobe,
                child: Text(context.tr('Open Hero Studio')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: skinCatalog.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final skin = skinCatalog[index];
                final unlocked = unlockedSkins.contains(skin.id);
                final equipped = equippedSkinId == skin.id;
                return Container(
                  width: 180,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        skin.primaryColor.withValues(alpha: 0.8),
                        skin.secondaryColor.withValues(alpha: 0.46),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: equipped
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.16),
                    ),
                    boxShadow: AppTheme.glow(skin.glowColor, blur: 22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(skin.icon, color: Colors.white),
                      const Spacer(),
                      Text(
                        context.tr(skin.name),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        equipped
                            ? context.tr('Equipped')
                            : unlocked
                                ? context.tr('Owned')
                                : context.tr(
                                    '{price} coins',
                                    values: {'price': skin.price},
                                  ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeDock extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onDebts;
  final VoidCallback onGoals;
  final VoidCallback onWardrobe;
  final VoidCallback onHall;

  const _HomeDock({
    required this.onAddExpense,
    required this.onDebts,
    required this.onGoals,
    required this.onWardrobe,
    required this.onHall,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      child: GlassCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        radius: 28,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _DockButton(
              icon: Icons.add_box_rounded,
              label: context.tr('Log'),
              onTap: onAddExpense,
            ),
            _DockButton(icon: Icons.gavel_rounded, label: context.tr('Debt'), onTap: onDebts),
            _DockButton(icon: Icons.savings_rounded, label: context.tr('Goals'), onTap: onGoals),
            _DockButton(icon: Icons.person_rounded, label: context.tr('Hero'), onTap: onWardrobe),
            _DockButton(icon: Icons.workspace_premium_rounded, label: context.tr('Hall'), onTap: onHall),
          ],
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DockButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _TopPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TopPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.accent),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _VitalChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 10),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _MiniInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall),
                Text(value, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.94),
              color.withValues(alpha: 0.42),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: AppTheme.glow(color, blur: 20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const Spacer(),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.84),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.32)),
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
