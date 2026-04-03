import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../game/game_content.dart';
import '../providers/game_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/avatar_widget.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final user = gp.user;
    if (user == null) return const SizedBox.shrink();

    final starterHeroes = avatarCatalog
        .where((avatar) => avatar.id == 'atlas' || avatar.id == 'nova')
        .toList();
    final unlockableHeroes = avatarCatalog
        .where((avatar) => avatar.id != 'atlas' && avatar.id != 'nova')
        .toList();

    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Hero Studio'))),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  radius: 32,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Current Hero'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${context.tr(gp.currentAvatar.name)} / ${context.tr(gp.currentSkin.name)}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppTheme.coinGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              context.tr('{coins} coins', values: {'coins': user.coins}),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.bgDark,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: AvatarWidget(
                          state: user.avatarState,
                          avatar: gp.currentAvatar,
                          skin: gp.currentSkin,
                          portraitUrl: user.profileImageUrl,
                          size: 240,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        context.tr(
                          'Hero progression follows your money behavior. You can switch between boy and girl starters anytime.',
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _ProgressPill(
                            icon: Icons.auto_awesome_rounded,
                            label: context.tr(
                              'Level {level}',
                              values: {'level': user.level},
                            ),
                            color: AppTheme.accent,
                          ),
                          _ProgressPill(
                            icon: Icons.people_alt_rounded,
                            label: context.tr(
                              '{count} heroes',
                              values: {'count': user.unlockedAvatars.length},
                            ),
                            color: AppTheme.primaryEnd,
                          ),
                          _ProgressPill(
                            icon: Icons.checkroom_rounded,
                            label: context.tr(
                              '{count} skins',
                              values: {'count': user.unlockedSkins.length},
                            ),
                            color: AppTheme.gold,
                          ),
                          _ProgressPill(
                            icon: Icons.favorite_rounded,
                            label: context.trDynamic(user.avatarState).toUpperCase(),
                            color: user.avatarState == 'happy'
                                ? AppTheme.success
                                : AppTheme.warning,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.tr('Pick Your Starter'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(
                    'Switch between a boy or girl hero whenever you want.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 520;
                    final children = starterHeroes
                        .map(
                          (avatar) => _StarterHeroCard(
                            avatar: avatar,
                            selected: user.selectedAvatar == avatar.id,
                            currentSkin: gp.currentSkin,
                            onTap: () => _handleAvatarTap(context, gp, avatar),
                          ),
                        )
                        .toList();

                    if (wide) {
                      return Row(
                        children: [
                          Expanded(child: children[0]),
                          const SizedBox(width: 12),
                          Expanded(child: children[1]),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        children[0],
                        const SizedBox(height: 12),
                        children[1],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  context.tr('Unlock More Heroes'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(
                    'More advanced characters open as your run gets stronger.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),
                for (final avatar in unlockableHeroes) ...[
                  _UnlockHeroCard(
                    avatar: avatar,
                    isSelected: user.selectedAvatar == avatar.id,
                    isUnlocked: user.unlockedAvatars.contains(avatar.id),
                    onTap: () => _handleAvatarTap(context, gp, avatar),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 6),
                Text(
                  context.tr('Hero Portrait'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  user.profileImageUrl == null
                      ? context.tr(
                          'Upload a real portrait if you want the character to feel more personal.',
                        )
                      : context.tr(
                          'Your real portrait is linked. You can still use the game hero anytime.',
                        ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: gp.isUploadingPortrait
                            ? null
                            : () => gp.uploadHeroPortrait(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded),
                        label: Text(
                          gp.isUploadingPortrait
                              ? context.tr('Uploading...')
                              : context.tr('Pick From Gallery'),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: gp.isUploadingPortrait
                            ? null
                            : () => gp.uploadHeroPortrait(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: Text(context.tr('Take Photo')),
                      ),
                      if (user.profileImageUrl != null)
                        TextButton.icon(
                          onPressed:
                              gp.isUploadingPortrait ? null : gp.clearHeroPortrait,
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(context.tr('Use Game Hero')),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.tr('Skin Closet'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('Buy and equip skins to make the hero look stronger.'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: skinCatalog.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemBuilder: (context, index) {
                    final skin = skinCatalog[index];
                    final unlocked = user.unlockedSkins.contains(skin.id);
                    final equipped = user.equippedSkin == skin.id;
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            skin.primaryColor.withValues(alpha: 0.9),
                            skin.secondaryColor.withValues(alpha: 0.48),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: equipped
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.14),
                        ),
                        boxShadow: AppTheme.glow(skin.glowColor, blur: 20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(skin.icon, color: Colors.white, size: 28),
                                const Spacer(),
                                if (equipped)
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: Colors.white,
                                  ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              context.tr(skin.name),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.tr(skin.subtitle),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.tr(skin.description),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.74),
                                  ),
                            ),
                            const SizedBox(height: 12),
                            _ShopButton(
                              label: equipped
                                  ? context.tr('Equipped')
                                  : unlocked
                                      ? context.tr('Equip')
                                      : context.tr(
                                          '{price} coins',
                                          values: {'price': skin.price},
                                        ),
                              icon: unlocked
                                  ? Icons.check_circle_rounded
                                  : Icons.monetization_on_rounded,
                              color: equipped ? AppTheme.success : Colors.white,
                              onTap: () => _handleSkinTap(context, gp, skin),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleAvatarTap(
    BuildContext context,
    GameProvider gp,
    AvatarDefinition avatar,
  ) {
    final user = gp.user;
    if (user == null) return;

    if (user.unlockedAvatars.contains(avatar.id)) {
      gp.equipAvatar(avatar.id);
      _showStudioMessage(
        context,
        context.tr(
          '{name} is now active.',
          values: {'name': context.tr(avatar.name)},
        ),
      );
      return;
    }

    if (user.coins < avatar.price) {
      _showStudioMessage(
        context,
        context.tr(
          'Need {count} more coins for {name}.',
          values: {
            'count': avatar.price - user.coins,
            'name': context.tr(avatar.name),
          },
        ),
      );
      return;
    }

    gp.purchaseAvatar(avatar.id);
    _showStudioMessage(
      context,
      context.tr(
        '{name} unlocked.',
        values: {'name': context.tr(avatar.name)},
      ),
    );
  }

  void _handleSkinTap(
    BuildContext context,
    GameProvider gp,
    SkinDefinition skin,
  ) {
    final user = gp.user;
    if (user == null) return;

    if (user.unlockedSkins.contains(skin.id)) {
      gp.equipSkin(skin.id);
      _showStudioMessage(
        context,
        context.tr(
          '{name} equipped.',
          values: {'name': context.tr(skin.name)},
        ),
      );
      return;
    }

    if (user.coins < skin.price) {
      _showStudioMessage(
        context,
        context.tr(
          'Need {count} more coins for {name}.',
          values: {
            'count': skin.price - user.coins,
            'name': context.tr(skin.name),
          },
        ),
      );
      return;
    }

    gp.purchaseSkin(skin.id);
    _showStudioMessage(
      context,
      context.tr(
        '{name} purchased.',
        values: {'name': context.tr(skin.name)},
      ),
    );
  }

  void _showStudioMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _StarterHeroCard extends StatelessWidget {
  const _StarterHeroCard({
    required this.avatar,
    required this.selected,
    required this.currentSkin,
    required this.onTap,
  });

  final AvatarDefinition avatar;
  final bool selected;
  final SkinDefinition currentSkin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final genderLabel = avatar.id == 'atlas'
        ? context.tr('Boy Hero')
        : context.tr('Girl Hero');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: [
              avatar.auraColor.withValues(alpha: 0.85),
              AppTheme.bgCard.withValues(alpha: 0.84),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: selected ? Colors.white : Colors.white.withValues(alpha: 0.08),
            width: selected ? 1.4 : 1,
          ),
          boxShadow: AppTheme.glow(avatar.auraColor, blur: 18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    genderLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                const Spacer(),
                if (selected)
                  const Icon(Icons.check_circle_rounded, color: Colors.white),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: AvatarWidget(
                state: 'happy',
                avatar: avatar,
                skin: currentSkin,
                size: 136,
                showMoodChip: false,
              ),
            ),
            const SizedBox(height: 12),
                Text(
                  context.tr(avatar.name),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(avatar.styleTag),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(avatar.description),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  backgroundColor: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : Colors.white,
                  foregroundColor: selected ? Colors.white : AppTheme.bgDark,
                ),
                child: Text(
                  selected ? context.tr('Selected') : context.tr('Use This Hero'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnlockHeroCard extends StatelessWidget {
  const _UnlockHeroCard({
    required this.avatar,
    required this.isSelected,
    required this.isUnlocked,
    required this.onTap,
  });

  final AvatarDefinition avatar;
  final bool isSelected;
  final bool isUnlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: avatar.auraColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(avatar.crest, color: avatar.auraColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(avatar.name),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(avatar.className),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: avatar.auraColor,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(avatar.description),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: _ShopButton(
              label: isSelected
                  ? context.tr('Using')
                  : isUnlocked
                      ? context.tr('Equip')
                      : context.tr(
                          '{price} coins',
                          values: {'price': avatar.price},
                        ),
              icon: isUnlocked
                  ? Icons.check_circle_rounded
                  : Icons.monetization_on_rounded,
              color: isSelected ? AppTheme.success : avatar.auraColor,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopButton extends StatelessWidget {
  const _ShopButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(
        label,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.16),
        foregroundColor: Colors.white,
        side: BorderSide(color: color.withValues(alpha: 0.55)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }
}
