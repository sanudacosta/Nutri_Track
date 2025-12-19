import 'package:freezed_annotation/freezed_annotation.dart';
import 'notification_type.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String id,
    required String title,
    required String body,
    required NotificationType type,
    required DateTime createdAt,
    DateTime? scheduledFor,
    @Default(NotificationPriority.normal) NotificationPriority priority,
    @Default(false) bool isRead,
    @Default(false) bool isLocal,
    @Default(false) bool isScheduled,
    Map<String, dynamic>? data,
    String? imageUrl,
    String? actionUrl,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);
}

@freezed
class NotificationSettings with _$NotificationSettings {
  const factory NotificationSettings({
    // Meal Reminders
    @Default(true) bool mealReminders,
    @Default({'hour': 8, 'minute': 0}) Map<String, int> breakfastTime,
    @Default({'hour': 12, 'minute': 30}) Map<String, int> lunchTime,
    @Default({'hour': 19, 'minute': 0}) Map<String, int> dinnerTime,
    
    // Hydration
    @Default(true) bool waterReminders,
    @Default(2) int waterReminderInterval, // hours
    
    // Progress & Goals
    @Default(false) bool weightReminders,
    @Default(true) bool goalAchievements,
    
    // Reports & Content
    @Default(true) bool weeklyReports,
    @Default(false) bool tipsAndArticles,
    
    // System
    @Default(true) bool systemNotifications,
    @Default(true) bool adminAnnouncements,
    
    // General Settings
    @Default(true) bool soundEnabled,
    @Default(true) bool vibrationEnabled,
    @Default('08:00') String quietHoursStart,
    @Default('22:00') String quietHoursEnd,
  }) = _NotificationSettings;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);
}