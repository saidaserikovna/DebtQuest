import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import '../utils/app_theme.dart';

class StatBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;
  final String? trailingText;

  const StatBar({
    super.key,
    required this.label,
    required this.percent,
    this.color = AppTheme.accent,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    final safePercent = percent.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              children: [
                LinearPercentIndicator(
                  padding: EdgeInsets.zero,
                  lineHeight: 12,
                  percent: safePercent,
                  barRadius: const Radius.circular(12),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  linearGradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.6)],
                  ),
                  animation: true,
                  animationDuration: 650,
                ),
                Positioned(
                  left: (width - 18) * safePercent,
                  top: 2,
                  child: Container(
                    width: 18,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
