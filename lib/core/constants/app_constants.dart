// Core Constants
class AppConstants {
  // App Info
  static const String appName = 'NutriTrack';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String userIdKey = 'user_id';
  static const String userRoleKey = 'user_role';
  static const String isOnboardedKey = 'is_onboarded';
  static const String themeKey = 'theme_mode';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String categoriesCollection = 'categories';
  static const String mealsCollection = 'meals';
  static const String foodLogsCollection = 'food_logs';
  static const String goalsCollection = 'goals';
  static const String progressCollection = 'progress';

  // User Roles
  static const String adminRole = 'admin';
  static const String userRole = 'user';

  // Goal Types
  static const String weightLossGoal = 'weight_loss';
  static const String fatBurnGoal = 'fat_burn';
  static const String muscleBuildingGoal = 'muscle_building';
  static const String cardioFitnessGoal = 'cardio_fitness';
  static const String generalFitnessGoal = 'general_fitness';

  // Meal Types
  static const String breakfastMeal = 'breakfast';
  static const String lunchMeal = 'lunch';
  static const String dinnerMeal = 'dinner';
  static const String snackMeal = 'snack';

  // Animation Durations
  static const Duration shortDuration = Duration(milliseconds: 300);
  static const Duration mediumDuration = Duration(milliseconds: 500);
  static const Duration longDuration = Duration(milliseconds: 800);

  // Padding & Spacing
  static const double paddingXS = 4.0;
  static const double paddingSM = 8.0;
  static const double paddingMD = 16.0;
  static const double paddingLG = 24.0;
  static const double paddingXL = 32.0;

  // Border Radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusXXL = 32.0;

  // Icon Sizes
  static const double iconSM = 16.0;
  static const double iconMD = 24.0;
  static const double iconLG = 32.0;
  static const double iconXL = 48.0;

  // Font Sizes
  static const double fontSM = 12.0;
  static const double fontMD = 14.0;
  static const double fontLG = 16.0;
  static const double fontXL = 20.0;
  static const double fontXXL = 24.0;
  static const double fontXXXL = 32.0;
}
