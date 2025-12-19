import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/notification_model.dart';
import '../../data/models/notification_type.dart';
import '../../data/services/local_notification_service.dart';
import '../../data/services/fcm_service.dart';
import '../../data/services/meal_reminder_service.dart';

part 'notification_provider.g.dart';

// Notification settings provider
@Riverpod(keepAlive: true)
class NotificationSettingsNotifier extends _$NotificationSettingsNotifier {
  static const String _settingsKey = 'notification_settings';

  @override
  Future<NotificationSettings> build() async {
    return await _loadSettings();
  }

  // Load settings from SharedPreferences
  Future<NotificationSettings> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_settingsKey);

    if (jsonString != null) {
      try {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        return NotificationSettings.fromJson(json);
      } catch (e) {
        // Return default settings on error
      }
    }

    return const NotificationSettings(); // Default settings
  }

  // Save settings to SharedPreferences
  Future<void> _saveSettings(NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(settings.toJson());
    await prefs.setString(_settingsKey, jsonString);
  }

  // Update meal reminders
  Future<void> updateMealReminders(bool enabled) async {
    final currentSettings = await future;
    final newSettings = currentSettings.copyWith(mealReminders: enabled);

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);
    await _scheduleNotifications();
  }

  // Update meal times
  Future<void> updateMealTime(String meal, TimeOfDay time) async {
    final currentSettings = await future;
    NotificationSettings newSettings;

    final timeMap = {'hour': time.hour, 'minute': time.minute};

    switch (meal) {
      case 'breakfast':
        newSettings = currentSettings.copyWith(breakfastTime: timeMap);
        break;
      case 'lunch':
        newSettings = currentSettings.copyWith(lunchTime: timeMap);
        break;
      case 'dinner':
        newSettings = currentSettings.copyWith(dinnerTime: timeMap);
        break;
      default:
        return;
    }

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);

    // Update the reliable meal reminder service
    final mealReminderService = MealReminderService();
    mealReminderService.updateMealTimes(
      breakfast: TimeOfDay(
        hour: newSettings.breakfastTime['hour']!,
        minute: newSettings.breakfastTime['minute']!,
      ),
      lunch: TimeOfDay(
        hour: newSettings.lunchTime['hour']!,
        minute: newSettings.lunchTime['minute']!,
      ),
      dinner: TimeOfDay(
        hour: newSettings.dinnerTime['hour']!,
        minute: newSettings.dinnerTime['minute']!,
      ),
    );
  }

  // Update water reminders
  Future<void> updateWaterReminders(bool enabled, int? interval) async {
    final currentSettings = await future;
    final newSettings = currentSettings.copyWith(
      waterReminders: enabled,
      waterReminderInterval: interval ?? currentSettings.waterReminderInterval,
    );

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);
    await _scheduleNotifications();
  }

  // Update weight reminders
  Future<void> updateWeightReminders(bool enabled) async {
    final currentSettings = await future;
    final newSettings = currentSettings.copyWith(weightReminders: enabled);

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);
    await _scheduleNotifications();
  }

  // Update goal achievements
  Future<void> updateGoalAchievements(bool enabled) async {
    final currentSettings = await future;
    final newSettings = currentSettings.copyWith(goalAchievements: enabled);

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);
  }

  // Update weekly reports
  Future<void> updateWeeklyReports(bool enabled) async {
    final currentSettings = await future;
    final newSettings = currentSettings.copyWith(weeklyReports: enabled);

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);
  }

  // Update tips and articles
  Future<void> updateTipsAndArticles(bool enabled) async {
    final currentSettings = await future;
    final newSettings = currentSettings.copyWith(tipsAndArticles: enabled);

    state = AsyncValue.data(newSettings);
    await _saveSettings(newSettings);
  }

  // Schedule all notifications based on current settings
  Future<void> _scheduleNotifications() async {
    final settings = await future;
    final localService = LocalNotificationService();

    // Cancel existing notifications
    await localService.cancelAllNotifications();

    // Schedule meal reminders
    if (settings.mealReminders) {
      await _scheduleMealReminders(settings, localService);
    }

    // Schedule water reminders
    if (settings.waterReminders) {
      await _scheduleWaterReminders(settings, localService);
    }

    // Schedule weight reminders
    if (settings.weightReminders) {
      await _scheduleWeightReminders(localService);
    }

    // Debug: Show pending notifications
    await localService.debugPendingNotifications();
  }

  // Schedule meal reminders
  Future<void> _scheduleMealReminders(
    NotificationSettings settings,
    LocalNotificationService localService,
  ) async {
    debugPrint('🍽️ Scheduling meal reminders...');
    final meals = [
      ('breakfast', settings.breakfastTime, NotificationType.breakfastReminder),
      ('lunch', settings.lunchTime, NotificationType.lunchReminder),
      ('dinner', settings.dinnerTime, NotificationType.dinnerReminder),
    ];

    for (final (mealName, timeMap, type) in meals) {
      final time = TimeOfDay(
        hour: timeMap['hour']!,
        minute: timeMap['minute']!,
      );

      debugPrint(
        '🕐 Scheduling $mealName reminder for ${time.hour}:${time.minute.toString().padLeft(2, '0')}',
      );

      final notification = NotificationModel(
        id: '${type.id}_${DateTime.now().millisecondsSinceEpoch}',
        title: '${type.emoji} Time for ${mealName.capitalize()}!',
        body:
            'Don\'t forget to log your $mealName to stay on track with your nutrition goals.',
        type: type,
        createdAt: DateTime.now(),
        isLocal: true,
        isScheduled: true,
      );

      await localService.scheduleDailyNotification(
        notification: notification,
        time: time,
      );

      debugPrint(' Scheduled $mealName reminder (ID: ${notification.id})');
    }
  }

  // Schedule water reminders
  Future<void> _scheduleWaterReminders(
    NotificationSettings settings,
    LocalNotificationService localService,
  ) async {
    // Schedule water reminder every X hours during awake time
    final startHour = 8; // 8 AM
    final endHour = 22; // 10 PM
    final interval = settings.waterReminderInterval;

    for (int hour = startHour; hour < endHour; hour += interval) {
      final notification = NotificationModel(
        id: 'water_${hour}_${DateTime.now().millisecondsSinceEpoch}',
        title: '💧 Hydration Reminder',
        body: 'Time to drink some water! Stay hydrated throughout the day.',
        type: NotificationType.waterReminder,
        createdAt: DateTime.now(),
        isLocal: true,
        isScheduled: true,
      );

      await localService.scheduleDailyNotification(
        notification: notification,
        time: TimeOfDay(hour: hour, minute: 0),
      );
    }
  }

  // Schedule weight reminders (weekly)
  Future<void> _scheduleWeightReminders(
    LocalNotificationService localService,
  ) async {
    final notification = NotificationModel(
      id: 'weight_reminder_${DateTime.now().millisecondsSinceEpoch}',
      title: '⚖️ Weekly Weigh-in',
      body: 'Time for your weekly weigh-in! Track your progress.',
      type: NotificationType.weightReminder,
      createdAt: DateTime.now(),
      scheduledFor: _getNextWeeklyReminderTime(),
      isLocal: true,
      isScheduled: true,
    );

    await localService.scheduleNotification(notification);
  }

  // Get next weekly reminder time (every Sunday at 8 AM)
  DateTime _getNextWeeklyReminderTime() {
    final now = DateTime.now();
    var nextSunday = now.add(Duration(days: 7 - now.weekday));
    nextSunday = DateTime(
      nextSunday.year,
      nextSunday.month,
      nextSunday.day,
      8,
      0,
    );

    if (nextSunday.isBefore(now)) {
      nextSunday = nextSunday.add(const Duration(days: 7));
    }

    return nextSunday;
  }
}

// Notification history provider
@riverpod
class NotificationHistoryNotifier extends _$NotificationHistoryNotifier {
  static const String _historyKey = 'notification_history';

  @override
  Future<List<NotificationModel>> build() async {
    return await _loadHistory();
  }

  // Load notification history
  Future<List<NotificationModel>> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_historyKey);

    if (jsonString != null) {
      try {
        final jsonList = jsonDecode(jsonString) as List;
        return jsonList
            .map(
              (json) =>
                  NotificationModel.fromJson(json as Map<String, dynamic>),
            )
            .toList();
      } catch (e) {
        debugPrint('Error loading notification history: $e');
      }
    }

    return [];
  }

  // Save notification history
  Future<void> _saveHistory(List<NotificationModel> history) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = history
        .map((notification) => notification.toJson())
        .toList();
    final jsonString = jsonEncode(jsonList);
    await prefs.setString(_historyKey, jsonString);
  }

  // Add notification to history
  Future<void> addNotification(NotificationModel notification) async {
    final currentHistory = await future;
    final newHistory = [notification, ...currentHistory];

    // Keep only last 50 notifications
    final limitedHistory = newHistory.take(50).toList();

    state = AsyncValue.data(limitedHistory);
    await _saveHistory(limitedHistory);
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    final currentHistory = await future;
    final updatedHistory = currentHistory.map((notification) {
      return notification.id == notificationId
          ? notification.copyWith(isRead: true)
          : notification;
    }).toList();

    state = AsyncValue.data(updatedHistory);
    await _saveHistory(updatedHistory);
  }

  // Clear all notifications
  Future<void> clearHistory() async {
    state = const AsyncValue.data([]);
    await _saveHistory([]);
  }

  // Get unread count
  int get unreadCount {
    return state.valueOrNull?.where((n) => !n.isRead).length ?? 0;
  }
}

// Test notification provider
@riverpod
class TestNotificationNotifier extends _$TestNotificationNotifier {
  @override
  bool build() => false;

  // Send test notifications using Timer
  Future<void> sendTestNotification() async {
    state = true;

    final localService = ref.read(localNotificationServiceProvider);

    // Immediate notification
    final immediateNotification = NotificationModel(
      id: 'immediate_test_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Immediate Test',
      body: 'This appears right now!',
      type: NotificationType.adminAnnouncement,
      createdAt: DateTime.now(),
    );

    await localService.showNotification(immediateNotification);

    // Use Timer for delayed notification
    Timer(const Duration(seconds: 5), () async {
      final delayedNotification = NotificationModel(
        id: 'delayed_test_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Delayed Test',
        body: 'This appeared 5 seconds later! 🎉',
        type: NotificationType.adminAnnouncement,
        createdAt: DateTime.now(),
      );

      await localService.showNotification(delayedNotification);
    });

    // Reset state after 3 seconds
    await Future.delayed(const Duration(seconds: 3));
    state = false;
  }
}

// Service providers
@riverpod
LocalNotificationService localNotificationService(Ref ref) {
  return LocalNotificationService();
}

@riverpod
FCMService fcmService(Ref ref) {
  return FCMService();
}

// Extension for string capitalization
extension StringCapitalization on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
