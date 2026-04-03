import 'package:flutter/material.dart';

enum AvatarMood { happy, neutral, stressed, tired, sad }

enum RewardTone { success, warning, epic, danger, info }

class AvatarDefinition {
  final String id;
  final String name;
  final String className;
  final String description;
  final String styleTag;
  final Color skinTone;
  final Color hairColor;
  final Color auraColor;
  final IconData crest;
  final bool starter;
  final int price;

  const AvatarDefinition({
    required this.id,
    required this.name,
    required this.className,
    required this.description,
    required this.styleTag,
    required this.skinTone,
    required this.hairColor,
    required this.auraColor,
    required this.crest,
    this.starter = false,
    this.price = 0,
  });
}

class SkinDefinition {
  final String id;
  final String name;
  final String subtitle;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;
  final Color glowColor;
  final IconData icon;
  final bool starter;
  final int price;

  const SkinDefinition({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
    required this.glowColor,
    required this.icon,
    this.starter = false,
    this.price = 0,
  });
}

class AchievementDefinition {
  final String key;
  final String title;
  final String description;
  final String reward;
  final IconData icon;
  final Color color;

  const AchievementDefinition({
    required this.key,
    required this.title,
    required this.description,
    required this.reward,
    required this.icon,
    required this.color,
  });
}

class MissionDefinition {
  final String key;
  final String title;
  final String description;
  final String rewardLabel;
  final IconData icon;
  final int xpReward;
  final int coinReward;
  final Color color;

  const MissionDefinition({
    required this.key,
    required this.title,
    required this.description,
    required this.rewardLabel,
    required this.icon,
    required this.xpReward,
    required this.coinReward,
    required this.color,
  });
}

class MissionProgress {
  final MissionDefinition definition;
  final double progress;
  final String progressLabel;
  final bool isCompleted;
  final bool isClaimed;

  const MissionProgress({
    required this.definition,
    required this.progress,
    required this.progressLabel,
    required this.isCompleted,
    required this.isClaimed,
  });
}

class RewardPacket {
  final String title;
  final String message;
  final IconData icon;
  final RewardTone tone;
  final int xp;
  final int coins;
  final String? unlockLabel;

  const RewardPacket({
    required this.title,
    required this.message,
    required this.icon,
    this.tone = RewardTone.success,
    this.xp = 0,
    this.coins = 0,
    this.unlockLabel,
  });
}

const List<AvatarDefinition> avatarCatalog = [
  AvatarDefinition(
    id: 'atlas',
    name: 'Atlas',
    className: 'Male Student',
    description: 'Balanced explorer with calm focus and solid willpower.',
    styleTag: 'Campus Calm',
    skinTone: Color(0xFFD9A273),
    hairColor: Color(0xFF1E293B),
    auraColor: Color(0xFF4F46E5),
    crest: Icons.school_rounded,
    starter: true,
  ),
  AvatarDefinition(
    id: 'nova',
    name: 'Nova',
    className: 'Female Student',
    description: 'Fast learner with bright comeback energy.',
    styleTag: 'Bright Focus',
    skinTone: Color(0xFFE3B58A),
    hairColor: Color(0xFF311847),
    auraColor: Color(0xFF7C3AED),
    crest: Icons.auto_awesome_rounded,
    starter: true,
  ),
  AvatarDefinition(
    id: 'rush',
    name: 'Rush',
    className: 'Sporty Style',
    description: 'Momentum specialist who turns discipline into speed.',
    styleTag: 'Street Athlete',
    skinTone: Color(0xFFB98356),
    hairColor: Color(0xFF0F172A),
    auraColor: Color(0xFF22D3EE),
    crest: Icons.bolt_rounded,
    price: 140,
  ),
  AvatarDefinition(
    id: 'sage',
    name: 'Sage',
    className: 'Smart Style',
    description: 'Strategic planner built for long streaks and clean wins.',
    styleTag: 'Sharp Mind',
    skinTone: Color(0xFFC68F61),
    hairColor: Color(0xFF4B5563),
    auraColor: Color(0xFF10B981),
    crest: Icons.psychology_alt_rounded,
    price: 180,
  ),
  AvatarDefinition(
    id: 'luxe',
    name: 'Luxe',
    className: 'Premium Style',
    description: 'Endgame avatar for players who dominate their economy.',
    styleTag: 'Luxury Power',
    skinTone: Color(0xFFD8A57A),
    hairColor: Color(0xFF09090B),
    auraColor: Color(0xFFF59E0B),
    crest: Icons.diamond_rounded,
    price: 280,
  ),
];

const List<SkinDefinition> skinCatalog = [
  SkinDefinition(
    id: 'starter_uniform',
    name: 'Starter Uniform',
    subtitle: 'Campus basic',
    description: 'Reliable daily fit that keeps your run stable.',
    primaryColor: Color(0xFF4338CA),
    secondaryColor: Color(0xFF0EA5E9),
    glowColor: Color(0xFF6366F1),
    icon: Icons.shield_rounded,
    starter: true,
  ),
  SkinDefinition(
    id: 'street_casual',
    name: 'Street Casual',
    subtitle: 'Comfort build',
    description: 'Relaxed hoodie set with soft cyan pulse.',
    primaryColor: Color(0xFF0F766E),
    secondaryColor: Color(0xFF22D3EE),
    glowColor: Color(0xFF22D3EE),
    icon: Icons.nightlife_rounded,
    price: 90,
  ),
  SkinDefinition(
    id: 'sprint_kit',
    name: 'Sprint Kit',
    subtitle: 'Sport burst',
    description: 'High-energy fit for streak grinding.',
    primaryColor: Color(0xFFEA580C),
    secondaryColor: Color(0xFFF59E0B),
    glowColor: Color(0xFFF97316),
    icon: Icons.flash_on_rounded,
    price: 120,
  ),
  SkinDefinition(
    id: 'scholar_blazer',
    name: 'Scholar Blazer',
    subtitle: 'Smart class',
    description: 'Sharp blazer unlocked by debt discipline.',
    primaryColor: Color(0xFF0F172A),
    secondaryColor: Color(0xFF38BDF8),
    glowColor: Color(0xFF38BDF8),
    icon: Icons.menu_book_rounded,
    price: 160,
  ),
  SkinDefinition(
    id: 'neon_royal',
    name: 'Neon Royal',
    subtitle: 'Premium aura',
    description: 'Late-game skin that turns your avatar into a raid boss.',
    primaryColor: Color(0xFF6D28D9),
    secondaryColor: Color(0xFFF59E0B),
    glowColor: Color(0xFFC084FC),
    icon: Icons.emoji_events_rounded,
    price: 240,
  ),
  SkinDefinition(
    id: 'rose_wave',
    name: 'Rose Wave',
    subtitle: 'Soft premium',
    description: 'Glossy pink-purple outfit with cleaner city-night energy.',
    primaryColor: Color(0xFFDB2777),
    secondaryColor: Color(0xFF8B5CF6),
    glowColor: Color(0xFFF472B6),
    icon: Icons.favorite_rounded,
    price: 130,
  ),
  SkinDefinition(
    id: 'midnight_formal',
    name: 'Midnight Formal',
    subtitle: 'Black tie',
    description: 'Dark tailored fit for a more mature and premium look.',
    primaryColor: Color(0xFF111827),
    secondaryColor: Color(0xFF334155),
    glowColor: Color(0xFF93C5FD),
    icon: Icons.nightlife_rounded,
    price: 190,
  ),
  SkinDefinition(
    id: 'mint_blossom',
    name: 'Mint Blossom',
    subtitle: 'Fresh fit',
    description: 'Bright mint-and-rose skin with a softer modern campus style.',
    primaryColor: Color(0xFF10B981),
    secondaryColor: Color(0xFFF9A8D4),
    glowColor: Color(0xFF6EE7B7),
    icon: Icons.local_florist_rounded,
    price: 150,
  ),
  SkinDefinition(
    id: 'sunset_street',
    name: 'Sunset Street',
    subtitle: 'Urban glow',
    description: 'Orange-magenta jacket built for a more expressive avatar vibe.',
    primaryColor: Color(0xFFF97316),
    secondaryColor: Color(0xFFEC4899),
    glowColor: Color(0xFFF59E0B),
    icon: Icons.wb_twilight_rounded,
    price: 145,
  ),
  SkinDefinition(
    id: 'ice_edge',
    name: 'Ice Edge',
    subtitle: 'Crystal fit',
    description: 'Clean frosted jacket with a cooler, sharper fashion line.',
    primaryColor: Color(0xFF0F766E),
    secondaryColor: Color(0xFFBFDBFE),
    glowColor: Color(0xFF67E8F9),
    icon: Icons.ac_unit_rounded,
    price: 170,
  ),
];

const List<AchievementDefinition> achievementCatalog = [
  AchievementDefinition(
    key: 'first_log',
    title: 'First Step',
    description: 'Log your first expense and enter the run.',
    reward: '+20 coins',
    icon: Icons.rocket_launch_rounded,
    color: Color(0xFF22D3EE),
  ),
  AchievementDefinition(
    key: 'budget_guard',
    title: 'Budget Guard',
    description: 'Finish a day under budget.',
    reward: 'HUD glow title',
    icon: Icons.verified_rounded,
    color: Color(0xFF10B981),
  ),
  AchievementDefinition(
    key: 'streak_3',
    title: 'Combo x3',
    description: 'Reach a 3-day streak.',
    reward: 'Sprint Kit unlock',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFF59E0B),
  ),
  AchievementDefinition(
    key: 'streak_7',
    title: 'Unbroken Week',
    description: 'Reach a 7-day streak.',
    reward: '+50 coins',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFFF59E0B),
  ),
  AchievementDefinition(
    key: 'first_debt_paid',
    title: 'Debt Slayer',
    description: 'Pay off one debt fully.',
    reward: 'Scholar Blazer unlock',
    icon: Icons.gavel_rounded,
    color: Color(0xFFEF4444),
  ),
  AchievementDefinition(
    key: 'first_goal',
    title: 'Future Funded',
    description: 'Complete your first savings goal.',
    reward: 'Neon Royal chance',
    icon: Icons.flag_circle_rounded,
    color: Color(0xFF8B5CF6),
  ),
  AchievementDefinition(
    key: 'wardrobe_upgrade',
    title: 'Style Switch',
    description: 'Equip a non-starter skin.',
    reward: '+15 coins',
    icon: Icons.checkroom_rounded,
    color: Color(0xFFEC4899),
  ),
];

const List<MissionDefinition> missionCatalog = [
  MissionDefinition(
    key: 'log_expense',
    title: 'Scout Report',
    description: 'Log today\'s spending to keep the avatar in sync.',
    rewardLabel: '+12 XP  +6 coins',
    icon: Icons.receipt_long_rounded,
    xpReward: 12,
    coinReward: 6,
    color: Color(0xFF22D3EE),
  ),
  MissionDefinition(
    key: 'stay_budget',
    title: 'Shield The Budget',
    description: 'End the day under your spending limit.',
    rewardLabel: '+18 XP  +10 coins',
    icon: Icons.shield_moon_rounded,
    xpReward: 18,
    coinReward: 10,
    color: Color(0xFF10B981),
  ),
  MissionDefinition(
    key: 'repay_debt',
    title: 'Break A Chain',
    description: 'Repay at least one debt chunk today.',
    rewardLabel: '+20 XP  +12 coins',
    icon: Icons.link_off_rounded,
    xpReward: 20,
    coinReward: 12,
    color: Color(0xFFF97316),
  ),
  MissionDefinition(
    key: 'save_goal',
    title: 'Fund The Dream',
    description: 'Send money into any savings goal.',
    rewardLabel: '+20 XP  +12 coins',
    icon: Icons.savings_rounded,
    xpReward: 20,
    coinReward: 12,
    color: Color(0xFF8B5CF6),
  ),
  MissionDefinition(
    key: 'streak_push',
    title: 'Keep The Combo',
    description: 'Push your streak to 3 days.',
    rewardLabel: '+25 XP  +15 coins',
    icon: Icons.whatshot_rounded,
    xpReward: 25,
    coinReward: 15,
    color: Color(0xFFF59E0B),
  ),
];

AvatarDefinition avatarById(String id) {
  return avatarCatalog.firstWhere(
    (avatar) => avatar.id == id,
    orElse: () => avatarCatalog.first,
  );
}

SkinDefinition skinById(String id) {
  return skinCatalog.firstWhere(
    (skin) => skin.id == id,
    orElse: () => skinCatalog.first,
  );
}

AchievementDefinition achievementByKey(String key) {
  return achievementCatalog.firstWhere(
    (achievement) => achievement.key == key,
    orElse: () => achievementCatalog.first,
  );
}
