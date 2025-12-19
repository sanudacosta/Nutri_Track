// ignore_for_file: unreachable_switch_default

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../models/notification_model.dart';
import '../models/notification_type.dart';

class LocalNotificationService {
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // Initialize the service
  Future<void> initialize() async {
    if (_initialized) return;

    // Request permissions
    await _requestPermissions();

    // Android initialization
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS initialization
    const iosSettings = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  // Request necessary permissions
  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      // Request notification permission for Android 13+
      await Permission.notification.request();

      // For Android 13+ (API level 33+)
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
    }

    if (Platform.isIOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // TODO: Handle notification tap navigation
  }

  // Show immediate notification
  Future<void> showNotification(NotificationModel notification) async {
    if (!_initialized) await initialize();

    await _notifications.show(
      notification.hashCode,
      '${notification.type.emoji} ${notification.title}',
      notification.body,
      _buildNotificationDetails(notification),
      payload: notification.id,
    );
  }

  // Schedule notification
  Future<void> scheduleNotification(NotificationModel notification) async {
    if (!_initialized) await initialize();
    if (notification.scheduledFor == null) return;

    final scheduledDate = tz.TZDateTime.from(
      notification.scheduledFor!,
      tz.local,
    );

    final now = tz.TZDateTime.now(tz.local);

    // Use exact scheduling for short delays (< 1 minute)
    final isShortDelay = scheduledDate.difference(now).inMinutes < 1;
    final scheduleMode = isShortDelay
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    try {
      await _notifications.zonedSchedule(
        notification.hashCode,
        '${notification.type.emoji} ${notification.title}',
        notification.body,
        scheduledDate,
        _buildNotificationDetails(notification),
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: notification.id,
      );
    } catch (e) {
      // Silent fail
    }
  }

  // Schedule recurring notification
  Future<void> scheduleRecurringNotification({
    required NotificationModel notification,
    required RepeatInterval repeatInterval,
  }) async {
    if (!_initialized) await initialize();
    if (notification.scheduledFor == null) return;

    await _notifications.periodicallyShow(
      notification.hashCode,
      '${notification.type.emoji} ${notification.title}',
      notification.body,
      repeatInterval,
      _buildNotificationDetails(notification),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: notification.id,
    );
  }

  // Schedule daily notification at specific time
  Future<void> scheduleDailyNotification({
    required NotificationModel notification,
    required TimeOfDay time,
  }) async {
    if (!_initialized) await initialize();

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    debugPrint('Current time: ${now.toString()}');
    debugPrint('Scheduling notification for: ${scheduledDate.toString()}');

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
      debugPrint(
        'Time has passed today, rescheduled for tomorrow: ${scheduledDate.toString()}',
      );
    }

    try {
      await _notifications.zonedSchedule(
        notification.hashCode,
        '${notification.type.emoji} ${notification.title}',
        notification.body,
        scheduledDate,
        _buildNotificationDetails(notification),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: notification.id,
      );

      debugPrint(
        'Successfully scheduled notification (hashCode: ${notification.hashCode})',
      );
    } catch (e) {
      debugPrint('Failed to schedule notification: $e');
    }
  }

  // Cancel notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // Debug method to show all pending notifications
  Future<void> debugPendingNotifications() async {
    final pending = await getPendingNotifications();
    debugPrint('📋 Pending notifications count: ${pending.length}');

    for (final notification in pending) {
      debugPrint(
        '  - ID: ${notification.id}, Title: ${notification.title}, Body: ${notification.body}',
      );
    }
  }

  // Build notification details
  NotificationDetails _buildNotificationDetails(
    NotificationModel notification,
  ) {
    // Android details
    final androidDetails = AndroidNotificationDetails(
      _getChannelId(notification.type),
      _getChannelName(notification.type),
      channelDescription: _getChannelDescription(notification.type),
      importance: _getImportance(notification.priority),
      priority: _getPriority(notification.priority),
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: notification.imageUrl != null
          ? FilePathAndroidBitmap(notification.imageUrl!)
          : null,
    );

    // iOS details
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  // Get channel ID based on notification type
  String _getChannelId(NotificationType type) {
    switch (type) {
      case NotificationType.breakfastReminder:
      case NotificationType.lunchReminder:
      case NotificationType.dinnerReminder:
        return 'meal_reminders';
      case NotificationType.waterReminder:
        return 'hydration';
      case NotificationType.weightReminder:
      case NotificationType.goalAchievement:
        return 'progress_goals';
      case NotificationType.weeklyReport:
      case NotificationType.tipsAndArticles:
        return 'reports_content';
      case NotificationType.adminAnnouncement:
      case NotificationType.mealPlanUpdate:
      case NotificationType.systemUpdate:
        return 'admin_system';
      default:
        return 'general';
    }
  }

  // Get channel name
  String _getChannelName(NotificationType type) {
    switch (type) {
      case NotificationType.breakfastReminder:
      case NotificationType.lunchReminder:
      case NotificationType.dinnerReminder:
        return 'Meal Reminders';
      case NotificationType.waterReminder:
        return 'Hydration Reminders';
      case NotificationType.weightReminder:
      case NotificationType.goalAchievement:
        return 'Progress & Goals';
      case NotificationType.weeklyReport:
      case NotificationType.tipsAndArticles:
        return 'Reports & Content';
      case NotificationType.adminAnnouncement:
      case NotificationType.mealPlanUpdate:
      case NotificationType.systemUpdate:
        return 'Admin & System';
      default:
        return 'General Notifications';
    }
  }

  // Get channel description
  String _getChannelDescription(NotificationType type) {
    return 'Notifications for ${_getChannelName(type).toLowerCase()}';
  }

  // Get importance level
  Importance _getImportance(NotificationPriority priority) {
    switch (priority) {
      case NotificationPriority.low:
        return Importance.low;
      case NotificationPriority.normal:
        return Importance.defaultImportance;
      case NotificationPriority.high:
        return Importance.high;
      case NotificationPriority.urgent:
        return Importance.max;
    }
  }

  // Get priority level
  Priority _getPriority(NotificationPriority priority) {
    switch (priority) {
      case NotificationPriority.low:
        return Priority.low;
      case NotificationPriority.normal:
        return Priority.defaultPriority;
      case NotificationPriority.high:
        return Priority.high;
      case NotificationPriority.urgent:
        return Priority.max;
    }
  }
}
