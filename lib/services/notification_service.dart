import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import 'firestore_service.dart';

const AndroidNotificationChannel _debtQuestChannel = AndroidNotificationChannel(
  'debtquest_rewards',
  'DebtQuest Rewards',
  description: 'Quest alerts, streak nudges, and reward popups.',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> debtQuestFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.instance.initialize();
  await NotificationService.instance.showRemoteMessage(message);
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  static const String _webVapidKey =
      String.fromEnvironment('FIREBASE_WEB_VAPID_KEY');
  static const String dailyReminderPreferenceKey = 'daily_reminders_enabled';

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirestoreService _firestore = FirestoreService();

  bool _initialized = false;
  bool _tokenRefreshBound = false;

  Future<void> initialize() async {
    if (_initialized) return;

    FirebaseMessaging.onMessage.listen(showRemoteMessage);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notification opened app: ${message.messageId}');
    });

    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(
        debtQuestFirebaseMessagingBackgroundHandler,
      );

      await _localNotifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_debtQuestChannel);

      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    _initialized = true;
  }

  Future<AuthorizationStatus> getAuthorizationStatus() async {
    await initialize();
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus;
  }

  Future<void> syncForUser(String uid) async {
    await initialize();

    final status = await getAuthorizationStatus();
    if (status != AuthorizationStatus.authorized &&
        status != AuthorizationStatus.provisional) {
      return;
    }

    await _registerToken(uid);

    if (!_tokenRefreshBound) {
      _tokenRefreshBound = true;
      _messaging.onTokenRefresh.listen((token) {
        if (token.isEmpty) return;
        _saveToken(uid, token);
      });
    }

    if (!kIsWeb) {
      await _maybeShowDailyQuestNudge();
    }
  }

  Future<AuthorizationStatus> requestPermissionForUser(String uid) async {
    await initialize();
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    final status = settings.authorizationStatus;
    if (status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional) {
      await _registerToken(uid);
      await _maybeShowDailyQuestNudge();
    }
    return status;
  }

  Future<void> showRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null || kIsWeb) return;

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _debtQuestChannel.id,
          _debtQuestChannel.name,
          channelDescription: _debtQuestChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showQuestNudge({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    await initialize();
    await _localNotifications.show(
      title.hashCode ^ body.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _debtQuestChannel.id,
          _debtQuestChannel.name,
          channelDescription: _debtQuestChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> _saveToken(String uid, String token) async {
    await _firestore.updateUserFields(uid, {
      'notificationTokens': FieldValue.arrayUnion([token]),
    });
  }

  Future<void> _registerToken(String uid) async {
    final token = kIsWeb
        ? (_webVapidKey.isEmpty
            ? null
            : await _messaging.getToken(vapidKey: _webVapidKey))
        : await _messaging.getToken();
    if (token != null && token.isNotEmpty) {
      await _saveToken(uid, token);
    } else if (kIsWeb) {
      debugPrint(
        'Web push token was not generated. Provide FIREBASE_WEB_VAPID_KEY to enable full web push delivery.',
      );
    }
  }

  Future<void> setDailyReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(dailyReminderPreferenceKey, enabled);
  }

  Future<bool> getDailyReminderEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(dailyReminderPreferenceKey) ?? true;
  }

  Future<void> _maybeShowDailyQuestNudge() async {
    final prefs = await SharedPreferences.getInstance();
    final remindersEnabled =
        prefs.getBool(dailyReminderPreferenceKey) ?? true;
    if (!remindersEnabled) return;
    final today = DateTime.now().toIso8601String().split('T').first;
    final lastShown = prefs.getString('last_debtquest_nudge_date');
    if (lastShown == today) return;

    final languageCode = prefs.getString('app_language') ?? 'en';
    await showQuestNudge(
      title: languageCode == 'ru' ? 'DebtQuest готов' : 'DebtQuest is ready',
      body: languageCode == 'ru'
          ? 'Вернись в игру и сохрани сегодняшнюю серию.'
          : 'Jump back in and keep today\'s streak alive.',
    );
    await prefs.setString('last_debtquest_nudge_date', today);
  }
}
