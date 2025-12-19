// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NotificationModelImpl _$$NotificationModelImplFromJson(
  Map<String, dynamic> json,
) => _$NotificationModelImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  type: $enumDecode(_$NotificationTypeEnumMap, json['type']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  scheduledFor: json['scheduledFor'] == null
      ? null
      : DateTime.parse(json['scheduledFor'] as String),
  priority:
      $enumDecodeNullable(_$NotificationPriorityEnumMap, json['priority']) ??
      NotificationPriority.normal,
  isRead: json['isRead'] as bool? ?? false,
  isLocal: json['isLocal'] as bool? ?? false,
  isScheduled: json['isScheduled'] as bool? ?? false,
  data: json['data'] as Map<String, dynamic>?,
  imageUrl: json['imageUrl'] as String?,
  actionUrl: json['actionUrl'] as String?,
);

Map<String, dynamic> _$$NotificationModelImplToJson(
  _$NotificationModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'type': _$NotificationTypeEnumMap[instance.type]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'scheduledFor': instance.scheduledFor?.toIso8601String(),
  'priority': _$NotificationPriorityEnumMap[instance.priority]!,
  'isRead': instance.isRead,
  'isLocal': instance.isLocal,
  'isScheduled': instance.isScheduled,
  'data': instance.data,
  'imageUrl': instance.imageUrl,
  'actionUrl': instance.actionUrl,
};

const _$NotificationTypeEnumMap = {
  NotificationType.breakfastReminder: 'breakfastReminder',
  NotificationType.lunchReminder: 'lunchReminder',
  NotificationType.dinnerReminder: 'dinnerReminder',
  NotificationType.waterReminder: 'waterReminder',
  NotificationType.weightReminder: 'weightReminder',
  NotificationType.goalAchievement: 'goalAchievement',
  NotificationType.weeklyReport: 'weeklyReport',
  NotificationType.tipsAndArticles: 'tipsAndArticles',
  NotificationType.adminAnnouncement: 'adminAnnouncement',
  NotificationType.mealPlanUpdate: 'mealPlanUpdate',
  NotificationType.systemUpdate: 'systemUpdate',
};

const _$NotificationPriorityEnumMap = {
  NotificationPriority.low: 'low',
  NotificationPriority.normal: 'normal',
  NotificationPriority.high: 'high',
  NotificationPriority.urgent: 'urgent',
};

_$NotificationSettingsImpl _$$NotificationSettingsImplFromJson(
  Map<String, dynamic> json,
) => _$NotificationSettingsImpl(
  mealReminders: json['mealReminders'] as bool? ?? true,
  breakfastTime:
      (json['breakfastTime'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {'hour': 8, 'minute': 0},
  lunchTime:
      (json['lunchTime'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {'hour': 12, 'minute': 30},
  dinnerTime:
      (json['dinnerTime'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {'hour': 19, 'minute': 0},
  waterReminders: json['waterReminders'] as bool? ?? true,
  waterReminderInterval: (json['waterReminderInterval'] as num?)?.toInt() ?? 2,
  weightReminders: json['weightReminders'] as bool? ?? false,
  goalAchievements: json['goalAchievements'] as bool? ?? true,
  weeklyReports: json['weeklyReports'] as bool? ?? true,
  tipsAndArticles: json['tipsAndArticles'] as bool? ?? false,
  systemNotifications: json['systemNotifications'] as bool? ?? true,
  adminAnnouncements: json['adminAnnouncements'] as bool? ?? true,
  soundEnabled: json['soundEnabled'] as bool? ?? true,
  vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
  quietHoursStart: json['quietHoursStart'] as String? ?? '08:00',
  quietHoursEnd: json['quietHoursEnd'] as String? ?? '22:00',
);

Map<String, dynamic> _$$NotificationSettingsImplToJson(
  _$NotificationSettingsImpl instance,
) => <String, dynamic>{
  'mealReminders': instance.mealReminders,
  'breakfastTime': instance.breakfastTime,
  'lunchTime': instance.lunchTime,
  'dinnerTime': instance.dinnerTime,
  'waterReminders': instance.waterReminders,
  'waterReminderInterval': instance.waterReminderInterval,
  'weightReminders': instance.weightReminders,
  'goalAchievements': instance.goalAchievements,
  'weeklyReports': instance.weeklyReports,
  'tipsAndArticles': instance.tipsAndArticles,
  'systemNotifications': instance.systemNotifications,
  'adminAnnouncements': instance.adminAnnouncements,
  'soundEnabled': instance.soundEnabled,
  'vibrationEnabled': instance.vibrationEnabled,
  'quietHoursStart': instance.quietHoursStart,
  'quietHoursEnd': instance.quietHoursEnd,
};
