import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../game/game_content.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';

class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    super.key,
    required this.state,
    required this.avatar,
    required this.skin,
    this.portraitUrl,
    this.size = 220,
    this.showMoodChip = true,
  });

  final String state;
  final AvatarDefinition avatar;
  final SkinDefinition skin;
  final String? portraitUrl;
  final double size;
  final bool showMoodChip;

  AvatarMood get mood {
    switch (state) {
      case 'happy':
        return AvatarMood.happy;
      case 'neutral':
        return AvatarMood.neutral;
      case 'stressed':
        return AvatarMood.stressed;
      case 'tired':
        return AvatarMood.tired;
      default:
        return AvatarMood.sad;
    }
  }

  bool get hasPortrait => portraitUrl != null && portraitUrl!.trim().isNotEmpty;
  bool get isFeminine => avatar.id == 'nova' || avatar.id == 'sage';
  bool get isPremium => avatar.id == 'luxe';

  @override
  Widget build(BuildContext context) {
    final moodColor = _moodColor(mood);
    final moodLabel = _moodLabel(context, mood);

    return SizedBox(
      width: size,
      height: size * 1.16,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    skin.glowColor.withValues(alpha: 0.30),
                    avatar.auraColor.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scaleXY(begin: 0.94, end: 1.04, duration: 2300.ms),
          ),
          Positioned(
            bottom: 10,
            child: Container(
              width: size * 0.56,
              height: size * 0.09,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    skin.glowColor.withValues(alpha: 0.34),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          _AnimatedAvatarShell(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: size * 0.58,
                  left: size * 0.17,
                  child: _Limb(
                    color: skin.primaryColor,
                    width: size * 0.09,
                    height: size * 0.24,
                    angle: -0.34,
                  ),
                ),
                Positioned(
                  top: size * 0.58,
                  right: size * 0.17,
                  child: _Limb(
                    color: skin.primaryColor,
                    width: size * 0.09,
                    height: size * 0.24,
                    angle: 0.34,
                  ),
                ),
                Positioned(
                  top: size * 0.83,
                  left: size * 0.39,
                  child: _Limb(
                    color: _shade(skin.primaryColor, 0.22),
                    width: size * 0.08,
                    height: size * 0.17,
                    angle: -0.04,
                  ),
                ),
                Positioned(
                  top: size * 0.83,
                  right: size * 0.39,
                  child: _Limb(
                    color: _shade(skin.primaryColor, 0.22),
                    width: size * 0.08,
                    height: size * 0.17,
                    angle: 0.04,
                  ),
                ),
                Positioned(
                  top: size * 0.17,
                  child: _Neck(
                    size: size * 0.14,
                    color: avatar.skinTone,
                  ),
                ),
                Positioned(
                  top: size * 0.25,
                  child: _BodyLayer(
                    skin: skin,
                    size: size,
                    feminine: isFeminine,
                  ),
                ),
                Positioned(
                  top: size * 0.07,
                  child: hasPortrait
                      ? _PortraitHead(
                          portraitUrl: portraitUrl!,
                          glowColor: skin.glowColor,
                          moodColor: moodColor,
                          size: size * 0.36,
                        )
                      : _HeroHead(
                          avatar: avatar,
                          mood: mood,
                          size: size * 0.37,
                          skinColor: avatar.skinTone,
                          feminine: isFeminine,
                        ),
                ),
                if (!hasPortrait)
                  Positioned(
                    top: size * 0.01,
                    child: _HairLayer(
                      avatar: avatar,
                      size: size * 0.43,
                      feminine: isFeminine,
                    ),
                  ),
                if (!hasPortrait)
                  Positioned(
                    top: size * 0.17,
                    child: _FaceLayer(
                      mood: mood,
                      feminine: isFeminine,
                      accent: moodColor,
                      size: size * 0.18,
                    ),
                  ),
                Positioned(
                  top: size * 0.03,
                  right: size * 0.06,
                  child: _AccessoryLayer(
                    avatar: avatar,
                    skin: skin,
                    size: size * 0.16,
                    premium: isPremium,
                  ),
                ),
              ],
            ),
          ),
          if (showMoodChip)
            Positioned(
              top: 0,
              left: 0,
              child: _MoodChip(
                color: moodColor,
                label: moodLabel,
              ),
            ),
        ],
      ),
    );
  }

  Color _moodColor(AvatarMood value) {
    switch (value) {
      case AvatarMood.happy:
        return AppTheme.success;
      case AvatarMood.neutral:
        return AppTheme.accent;
      case AvatarMood.stressed:
        return AppTheme.warning;
      case AvatarMood.tired:
        return AppTheme.gold;
      case AvatarMood.sad:
        return AppTheme.warning;
    }
  }

  String _moodLabel(BuildContext context, AvatarMood value) {
    switch (value) {
      case AvatarMood.happy:
        return context.tr('Happy');
      case AvatarMood.neutral:
        return context.tr('Focused');
      case AvatarMood.stressed:
        return context.tr('Stressed');
      case AvatarMood.tired:
        return context.tr('Tired');
      case AvatarMood.sad:
        return context.tr('Low');
    }
  }
}

class _AnimatedAvatarShell extends StatelessWidget {
  const _AnimatedAvatarShell({
    required this.size,
    required this.child,
  });

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.02,
      child: child,
    )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(begin: 0, end: -7, duration: 2200.ms)
        .scaleXY(begin: 0.99, end: 1.02, duration: 2200.ms);
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_rounded, size: 14, color: color),
          const SizedBox(width: 6),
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

class _PortraitHead extends StatelessWidget {
  const _PortraitHead({
    required this.portraitUrl,
    required this.glowColor,
    required this.moodColor,
    required this.size,
  });

  final String portraitUrl;
  final Color glowColor;
  final Color moodColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            glowColor.withValues(alpha: 0.92),
            moodColor.withValues(alpha: 0.72),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppTheme.glow(glowColor, blur: 24),
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              portraitUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(
                  color: Color(0xFF1E293B),
                  child: Icon(Icons.person_rounded, color: Colors.white, size: 48),
                );
              },
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.24),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroHead extends StatelessWidget {
  const _HeroHead({
    required this.avatar,
    required this.mood,
    required this.size,
    required this.skinColor,
    required this.feminine,
  });

  final AvatarDefinition avatar;
  final AvatarMood mood;
  final double size;
  final Color skinColor;
  final bool feminine;

  @override
  Widget build(BuildContext context) {
    final faceBottomRadius = feminine ? size * 0.34 : size * 0.22;
    return Container(
      width: size,
      height: size * 1.04,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _lighten(skinColor, 0.10),
            skinColor,
            _shade(skinColor, 0.10),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * 0.28),
          topRight: Radius.circular(size * 0.28),
          bottomLeft: Radius.circular(faceBottomRadius),
          bottomRight: Radius.circular(faceBottomRadius),
        ),
        boxShadow: AppTheme.glow(avatar.auraColor, blur: 18),
      ),
      child: Stack(
        children: [
          Positioned(
            left: size * 0.06,
            top: size * 0.36,
            child: _Ear(color: _shade(skinColor, 0.04)),
          ),
          Positioned(
            right: size * 0.06,
            top: size * 0.36,
            child: _Ear(color: _shade(skinColor, 0.04)),
          ),
          Positioned(
            top: size * 0.16,
            left: size * 0.12,
            right: size * 0.12,
            child: Container(
              height: size * 0.18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          if (mood == AvatarMood.happy)
            Positioned(
              bottom: size * 0.10,
              left: size * 0.20,
              right: size * 0.20,
              child: Container(
                height: size * 0.05,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HairLayer extends StatelessWidget {
  const _HairLayer({
    required this.avatar,
    required this.size,
    required this.feminine,
  });

  final AvatarDefinition avatar;
  final double size;
  final bool feminine;

  @override
  Widget build(BuildContext context) {
    final isRush = avatar.id == 'rush';
    final isLuxe = avatar.id == 'luxe';
    return SizedBox(
      width: size,
      height: size * 0.70,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: size,
            height: feminine ? size * 0.42 : size * 0.34,
            decoration: BoxDecoration(
              color: avatar.hairColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * 0.30),
                topRight: Radius.circular(size * 0.30),
                bottomLeft: Radius.circular(feminine ? size * 0.12 : size * 0.08),
                bottomRight: Radius.circular(feminine ? size * 0.12 : size * 0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.26),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),
          if (feminine)
            Positioned(
              top: size * 0.20,
              left: size * 0.02,
              child: Container(
                width: size * 0.16,
                height: size * 0.36,
                decoration: BoxDecoration(
                  color: avatar.hairColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          if (feminine)
            Positioned(
              top: size * 0.20,
              right: size * 0.02,
              child: Container(
                width: size * 0.16,
                height: size * 0.36,
                decoration: BoxDecoration(
                  color: avatar.hairColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          if (isRush)
            Positioned(
              top: size * 0.02,
              child: Container(
                width: size * 0.58,
                height: size * 0.08,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          if (isLuxe)
            Positioned(
              top: 0,
              child: Icon(
                Icons.diamond_rounded,
                color: AppTheme.gold,
                size: size * 0.16,
              ),
            ),
        ],
      ),
    );
  }
}

class _FaceLayer extends StatelessWidget {
  const _FaceLayer({
    required this.mood,
    required this.feminine,
    required this.accent,
    required this.size,
  });

  final AvatarMood mood;
  final bool feminine;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final eyeHeight = mood == AvatarMood.tired || mood == AvatarMood.sad ? 3.0 : 9.0;
    final eyebrowTilt = switch (mood) {
      AvatarMood.happy => 0.12,
      AvatarMood.stressed => -0.18,
      AvatarMood.tired => -0.06,
      AvatarMood.sad => -0.12,
      AvatarMood.neutral => 0.0,
    };

    return SizedBox(
      width: size * 2.1,
      height: size * 1.1,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: size * 0.16,
            child: _Brow(angle: eyebrowTilt, feminine: feminine),
          ),
          Positioned(
            top: 0,
            right: size * 0.16,
            child: _Brow(angle: -eyebrowTilt, feminine: feminine),
          ),
          Positioned(
            top: size * 0.20,
            left: size * 0.18,
            child: _Eye(height: eyeHeight, feminine: feminine),
          ),
          Positioned(
            top: size * 0.20,
            right: size * 0.18,
            child: _Eye(height: eyeHeight, feminine: feminine),
          ),
          Positioned(
            top: size * 0.34,
            left: size * 0.90,
            child: Container(
              width: 6,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: size * 0.05,
            left: size * 0.44,
            right: size * 0.44,
            child: _Mouth(
              mood: mood,
              color: accent,
              feminine: feminine,
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyLayer extends StatelessWidget {
  const _BodyLayer({
    required this.skin,
    required this.size,
    required this.feminine,
  });

  final SkinDefinition skin;
  final double size;
  final bool feminine;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 0.52,
      height: size * 0.52,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: size * 0.48,
            height: size * 0.46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _lighten(skin.primaryColor, 0.06),
                  skin.primaryColor,
                  skin.secondaryColor,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * 0.11),
                topRight: Radius.circular(size * 0.11),
                bottomLeft: Radius.circular(feminine ? size * 0.18 : size * 0.14),
                bottomRight: Radius.circular(feminine ? size * 0.18 : size * 0.14),
              ),
              boxShadow: AppTheme.glow(skin.glowColor, blur: 18),
            ),
          ),
          Positioned(
            top: size * 0.02,
            child: Container(
              width: size * 0.18,
              height: size * 0.10,
              decoration: BoxDecoration(
                color: skin.secondaryColor.withValues(alpha: 0.58),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(26),
                ),
              ),
            ),
          ),
          Positioned(
            top: size * 0.10,
            left: size * 0.08,
            right: size * 0.08,
            child: Container(
              height: size * 0.06,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            top: size * 0.22,
            left: size * 0.09,
            right: size * 0.09,
            child: Container(
              height: size * 0.04,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (feminine)
            Positioned(
              bottom: size * 0.03,
              child: Container(
                width: size * 0.18,
                height: size * 0.08,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AccessoryLayer extends StatelessWidget {
  const _AccessoryLayer({
    required this.avatar,
    required this.skin,
    required this.size,
    required this.premium,
  });

  final AvatarDefinition avatar;
  final SkinDefinition skin;
  final double size;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            skin.secondaryColor,
            skin.glowColor,
          ],
        ),
        boxShadow: AppTheme.glow(skin.glowColor, blur: 12),
      ),
      child: Icon(
        premium ? Icons.workspace_premium_rounded : avatar.crest,
        color: Colors.white,
        size: size * 0.50,
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  const _Eye({
    required this.height,
    required this.feminine,
  });

  final double height;
  final bool feminine;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: feminine ? 12 : 11,
      height: height,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _Brow extends StatelessWidget {
  const _Brow({
    required this.angle,
    required this.feminine,
  });

  final double angle;
  final bool feminine;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: feminine ? 16 : 18,
        height: 3,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.52),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _Mouth extends StatelessWidget {
  const _Mouth({
    required this.mood,
    required this.color,
    required this.feminine,
  });

  final AvatarMood mood;
  final Color color;
  final bool feminine;

  @override
  Widget build(BuildContext context) {
    final happy = mood == AvatarMood.happy;
    final stressed = mood == AvatarMood.stressed || mood == AvatarMood.sad;
    return Container(
      height: feminine ? 7 : 6,
      decoration: BoxDecoration(
        color: happy
            ? _lighten(color, 0.04)
            : stressed
                ? AppTheme.warning
                : color,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(happy ? 99 : 3),
          bottom: Radius.circular(happy ? 4 : 99),
        ),
      ),
    );
  }
}

class _Neck extends StatelessWidget {
  const _Neck({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 0.56,
      height: size,
      decoration: BoxDecoration(
        color: _shade(color, 0.03),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _Ear extends StatelessWidget {
  const _Ear({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _Limb extends StatelessWidget {
  const _Limb({
    required this.color,
    required this.width,
    required this.height,
    required this.angle,
  });

  final Color color;
  final double width;
  final double height;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _lighten(color, 0.04),
              color,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

Color _shade(Color color, double amount) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

Color _lighten(Color color, double amount) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}
