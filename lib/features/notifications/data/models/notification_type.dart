enum NotificationType {
  // Meal Reminders
  breakfastReminder('breakfast_reminder', 'Breakfast Reminder', '🍳'),
  lunchReminder('lunch_reminder', 'Lunch Reminder', '🥗'),
  dinnerReminder('dinner_reminder', 'Dinner Reminder', '🍽️'),
  
  // Hydration
  waterReminder('water_reminder', 'Water Reminder', '💧'),
  
  // Progress & Goals
  weightReminder('weight_reminder', 'Weight Tracking Reminder', '⚖️'),
  goalAchievement('goal_achievement', 'Goal Achievement', '🎯'),
  
  // Reports & Content
  weeklyReport('weekly_report', 'Weekly Report', '📊'),
  tipsAndArticles('tips_articles', 'Tips & Articles', '💡'),
  
  // Admin & System
  adminAnnouncement('admin_announcement', 'Admin Announcement', '📢'),
  mealPlanUpdate('meal_plan_update', 'New Meal Plan', '📋'),
  systemUpdate('system_update', 'System Update', '🔄');

  const NotificationType(this.id, this.displayName, this.emoji);

  final String id;
  final String displayName;
  final String emoji;

  static NotificationType fromId(String id) {
    return NotificationType.values.firstWhere(
      (type) => type.id == id,
      orElse: () => NotificationType.systemUpdate,
    );
  }
}

enum NotificationPriority {
  low('low'),
  normal('normal'),
  high('high'),
  urgent('urgent');

  const NotificationPriority(this.value);
  final String value;

  static NotificationPriority fromString(String value) {
    return NotificationPriority.values.firstWhere(
      (priority) => priority.value == value,
      orElse: () => NotificationPriority.normal,
    );
  }
}