import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';
import '../widgets/logo_widget.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    this.status = 'Loading your quest...',
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const LogoWidget(
                    size: 108,
                    withWordmark: false,
                  ).animate().fadeIn(duration: 320.ms).scale(
                        begin: const Offset(0.9, 0.9),
                        end: const Offset(1, 1),
                      ),
                  const SizedBox(height: 18),
                  Text(
                    'DebtQuest',
                    style: Theme.of(context).textTheme.displayMedium,
                  ).animate().fadeIn(delay: 120.ms),
                  const SizedBox(height: 10),
                  Text(
                    context.tr('Budget your run. Beat your debt.'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 220,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: const LinearProgressIndicator(
                        minHeight: 8,
                        backgroundColor: Color(0x2238BDF8),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.accent,
                        ),
                      ),
                    ),
                  ).animate(onPlay: (controller) => controller.repeat()).fade(),
                  const SizedBox(height: 16),
                  Text(
                    context.tr(status),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ).animate().fadeIn(delay: 280.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
