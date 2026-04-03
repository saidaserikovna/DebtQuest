import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';

enum AppLanguage { english, russian }

extension AppLanguageX on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.russian:
        return 'ru';
    }
  }

  String get label {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.russian:
        return 'Русский';
    }
  }
}

class AppSettingsProvider extends ChangeNotifier {
  AppSettingsProvider() {
    load();
  }

  static const String _languageKey = 'app_language';
  static const String _soundKey = 'sound_enabled';
  static const String _hapticsKey = 'haptics_enabled';

  AppLanguage _language = AppLanguage.english;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _loaded = false;
  AuthorizationStatus _notificationStatus = AuthorizationStatus.notDetermined;

  AppLanguage get language => _language;
  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get loaded => _loaded;
  AuthorizationStatus get notificationStatus => _notificationStatus;

  bool get notificationsEnabled =>
      _notificationStatus == AuthorizationStatus.authorized ||
      _notificationStatus == AuthorizationStatus.provisional;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _language = switch (prefs.getString(_languageKey)) {
      'ru' => AppLanguage.russian,
      _ => AppLanguage.english,
    };
    _soundEnabled = prefs.getBool(_soundKey) ?? true;
    _hapticsEnabled = prefs.getBool(_hapticsKey) ?? true;
    _notificationStatus = await NotificationService.instance.getAuthorizationStatus();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (_language == value) return;
    _language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, value.code);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, value);
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool value) async {
    _hapticsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, value);
    notifyListeners();
  }

  Future<void> setDailyReminderEnabled(bool value) async {
    await NotificationService.instance.setDailyReminderEnabled(value);
    notifyListeners();
  }

  Future<bool> getDailyReminderEnabled() {
    return NotificationService.instance.getDailyReminderEnabled();
  }

  Future<void> refreshNotificationStatus() async {
    _notificationStatus = await NotificationService.instance.getAuthorizationStatus();
    notifyListeners();
  }

  Future<void> requestNotificationPermission(String uid) async {
    _notificationStatus =
        await NotificationService.instance.requestPermissionForUser(uid);
    notifyListeners();
  }
}
