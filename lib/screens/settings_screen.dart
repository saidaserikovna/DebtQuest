import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/notification_service.dart';
import '../settings/app_settings_provider.dart';
import '../settings/app_text.dart';
import '../utils/app_theme.dart';
import '../widgets/game_background.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    final authUser = FirebaseAuth.instance.currentUser;

    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(context.tr('Settings'))),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Language'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr(
                        'App language changes immediately for the main UI.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _LanguageCard(
                            title: 'English',
                            selected: settings.language == AppLanguage.english,
                            onTap: () => settings.setLanguage(AppLanguage.english),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _LanguageCard(
                            title: 'Русский',
                            selected: settings.language == AppLanguage.russian,
                            onTap: () => settings.setLanguage(AppLanguage.russian),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr('Notification Access'),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        _StatusChip(status: settings.notificationStatus),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      settings.notificationsEnabled
                          ? context.tr('Notifications are enabled.')
                          : context.tr('Notifications are off or blocked.'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: authUser == null
                              ? null
                              : () async {
                                  await settings.requestNotificationPermission(
                                    authUser.uid,
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        settings.notificationsEnabled
                                            ? context.tr('Notifications are enabled.')
                                            : context.tr('Notifications are off or blocked.'),
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.notifications_active_rounded),
                          label: Text(context.tr('Allow notifications')),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            if (kIsWeb) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr(
                                      'Browser notification permission is handled here. Remote push on web still needs Firebase web messaging setup.',
                                    ),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            await NotificationService.instance.showQuestNudge(
                              title: context.tr('Quest reminder'),
                              body: context.tr(
                                'A reward is waiting in DebtQuest.',
                              ),
                            );
                          },
                          icon: const Icon(Icons.campaign_rounded),
                          label: Text(context.tr('Send test notification')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FutureBuilder<bool>(
                      future: settings.getDailyReminderEnabled(),
                      builder: (context, snapshot) {
                        final enabled = snapshot.data ?? true;
                        return SwitchListTile(
                          value: enabled,
                          activeThumbColor: AppTheme.accent,
                          contentPadding: EdgeInsets.zero,
                          title: Text(context.tr('Daily reminders')),
                          subtitle: Text(
                            context.tr('Notification Access'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          onChanged: (value) => settings.setDailyReminderEnabled(value),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Gameplay'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      value: settings.soundEnabled,
                      activeThumbColor: AppTheme.accent,
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.tr('Sound effects')),
                      onChanged: settings.setSoundEnabled,
                    ),
                    SwitchListTile(
                      value: settings.hapticsEnabled,
                      activeThumbColor: AppTheme.accent,
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.tr('Haptics')),
                      onChanged: settings.setHapticsEnabled,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: selected
                ? [AppTheme.primaryStart, AppTheme.primaryEnd]
                : [
                    Colors.white.withValues(alpha: 0.06),
                    Colors.white.withValues(alpha: 0.03),
                  ],
          ),
          border: Border.all(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AuthorizationStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AuthorizationStatus.authorized =>
        (context.tr('Allowed'), AppTheme.success),
      AuthorizationStatus.provisional =>
        (context.tr('Allowed'), AppTheme.accent),
      AuthorizationStatus.denied => (context.tr('Blocked'), AppTheme.warning),
      _ => (context.tr('Not decided'), AppTheme.gold),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.34)),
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
