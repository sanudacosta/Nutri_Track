import 'dart:async';
import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../models/notification_type.dart';
import 'local_notification_service.dart';

class MealReminderService {
  static final MealReminderService _instance = MealReminderService._internal();
  factory MealReminderService() => _instance;
  MealReminderService._internal();

  Timer? _timer;
  bool _isRunning = false;
  final LocalNotificationService _notificationService = LocalNotificationService();
  
  // Meal times (will be updated from settings)
  TimeOfDay? _breakfastTime;
  TimeOfDay? _lunchTime;
  TimeOfDay? _dinnerTime;
  
  // Track which meals have been reminded today
  String? _lastReminderDate;
  Set<String> _todayReminders = {};

  // Start the meal reminder service
  Future<void> start() async {
    if (_isRunning) return;
    
    _isRunning = true;
    
    // Check every minute
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _checkMealTimes();
    });
  }

  // Stop the service
  void stop() {
    _timer?.cancel();
    _isRunning = false;
  }

  // Update meal times
  void updateMealTimes({
    TimeOfDay? breakfast,
    TimeOfDay? lunch,
    TimeOfDay? dinner,
  }) {
    _breakfastTime = breakfast;
    _lunchTime = lunch;
    _dinnerTime = dinner;
    

  }

  // Check if it's time for any meal reminders
  void _checkMealTimes() {
    final now = DateTime.now();
    final currentTime = TimeOfDay.now();
    final today = '${now.year}-${now.month}-${now.day}';
    
    // Reset reminders for new day
    if (_lastReminderDate != today) {
      _lastReminderDate = today;
      _todayReminders.clear();
    }

    // Check breakfast
    if (_breakfastTime != null && 
        _isSameTime(currentTime, _breakfastTime!) && 
        !_todayReminders.contains('breakfast')) {
      _sendMealReminder('breakfast', '🍳 Time for Breakfast!');
      _todayReminders.add('breakfast');
    }

    // Check lunch
    if (_lunchTime != null && 
        _isSameTime(currentTime, _lunchTime!) && 
        !_todayReminders.contains('lunch')) {
      _sendMealReminder('lunch', '🥗 Time for Lunch!');
      _todayReminders.add('lunch');
    }

    // Check dinner
    if (_dinnerTime != null && 
        _isSameTime(currentTime, _dinnerTime!) && 
        !_todayReminders.contains('dinner')) {
      _sendMealReminder('dinner', '🍽️ Time for Dinner!');
      _todayReminders.add('dinner');
    }
  }

  // Check if two times are the same (within the same minute)
  bool _isSameTime(TimeOfDay current, TimeOfDay target) {
    return current.hour == target.hour && current.minute == target.minute;
  }

  // Send meal reminder notification
  Future<void> _sendMealReminder(String mealType, String title) async {
    final notification = NotificationModel(
      id: '${mealType}_reminder_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: 'Don\'t forget to log your $mealType to stay on track with your nutrition goals.',
      type: _getMealNotificationType(mealType),
      createdAt: DateTime.now(),
    );

    try {
      await _notificationService.showNotification(notification);
    } catch (e) {
      // Silent fail
    }
  }

  // Get notification type for meal
  NotificationType _getMealNotificationType(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return NotificationType.breakfastReminder;
      case 'lunch':
        return NotificationType.lunchReminder;
      case 'dinner':
        return NotificationType.dinnerReminder;
      default:
        return NotificationType.adminAnnouncement;
    }
  }
}