import 'package:flutter/material.dart';

import '../settings/app_text.dart';
import '../utils/app_theme.dart';

class LogoWidget extends StatelessWidget {
  final double size;
  final bool withWordmark;

  const LogoWidget({
    super.key,
    this.size = 84,
    this.withWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryStart,
            AppTheme.primaryEnd,
            AppTheme.accent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppTheme.glow(AppTheme.primaryStart, blur: 24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: size * 0.12,
            child: Icon(
              Icons.stars_rounded,
              size: size * 0.14,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          Positioned(
            top: size * 0.16,
            child: Icon(
              Icons.shield_moon_rounded,
              size: size * 0.34,
              color: Colors.white,
            ),
          ),
          Positioned(
            bottom: size * 0.12,
            child: Container(
              width: size * 0.34,
              height: size * 0.34,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.coinGradient,
              ),
              child: Center(
                child: Icon(
                  Icons.trending_up_rounded,
                  color: AppTheme.bgDark,
                  size: size * 0.19,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!withWordmark) return logo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'DebtQuest',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
            ),
            Text(
              context.tr('Play your budget. Beat your debt.'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}
