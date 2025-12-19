import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/food_entry_model.dart';
import '../../data/models/daily_nutrition_model.dart';
import '../../data/repositories/nutrition_repository.dart';
import '../../../shared/presentation/providers/user_provider.dart';

// Repository provider
final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository();
});

// Selected date for nutrition tracking
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// Food entries for selected date
final foodEntriesProvider = StreamProvider<List<FoodEntryModel>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  
  if (userId == null) return Stream.value([]);
  
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.streamFoodEntriesForDate(userId, selectedDate);
});

// Daily nutrition for selected date
final dailyNutritionProvider = StreamProvider<DailyNutritionModel?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  
  if (userId == null) return Stream.value(null);
  
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.streamDailyNutrition(userId, selectedDate);
});

// Today's nutrition (always current date)
final todayNutritionProvider = StreamProvider<DailyNutritionModel?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  
  if (userId == null) return Stream.value(null);
  
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.streamDailyNutrition(userId, DateTime.now());
});

// Grouped food entries by meal type
final groupedFoodEntriesProvider = Provider<Map<MealType, List<FoodEntryModel>>>((ref) {
  final entries = ref.watch(foodEntriesProvider).valueOrNull ?? [];
  
  final grouped = <MealType, List<FoodEntryModel>>{
    MealType.breakfast: [],
    MealType.lunch: [],
    MealType.dinner: [],
    MealType.snack: [],
  };
  
  for (final entry in entries) {
    grouped[entry.mealType]!.add(entry);
  }
  
  return grouped;
});

// Calories remaining for today
final caloriesRemainingProvider = Provider<int>((ref) {
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  final todayNutrition = ref.watch(todayNutritionProvider).valueOrNull;
  
  final goal = profile?.dailyCalorieGoal ?? 2000;
  final consumed = todayNutrition?.totalCalories.toInt() ?? 0;
  
  return goal - consumed;
});

// Nutrition state notifier for mutations
class NutritionStateNotifier extends StateNotifier<AsyncValue<void>> {
  final NutritionRepository _repository;
  final String? _userId;

  NutritionStateNotifier(this._repository, this._userId) 
      : super(const AsyncValue.data(null));

  Future<bool> addFoodEntry(FoodEntryModel entry) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.addFoodEntry(_userId, entry);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> updateFoodEntry(FoodEntryModel entry) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.updateFoodEntry(_userId, entry);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> deleteFoodEntry(String entryId, DateTime date) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.deleteFoodEntry(_userId, entryId, date);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> toggleFavorite(String entryId, bool isFavorite) async {
    if (_userId == null) return false;
    
    try {
      await _repository.toggleFavorite(_userId, entryId, isFavorite);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addWater(DateTime date, int amountMl) async {
    if (_userId == null) return false;
    
    try {
      await _repository.addWaterIntake(_userId, date, amountMl);
      return true;
    } catch (e) {
      return false;
    }
  }
}

final nutritionStateProvider = StateNotifierProvider<NutritionStateNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(nutritionRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  return NutritionStateNotifier(repository, userId);
});

// Favorite foods
final favoriteFoodsProvider = FutureProvider<List<FoodEntryModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.getFavoriteFoods(userId);
});

// Nutrition history for past week
final weeklyNutritionProvider = FutureProvider<List<DailyNutritionModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  
  final repository = ref.watch(nutritionRepositoryProvider);
  final endDate = DateTime.now();
  final startDate = endDate.subtract(const Duration(days: 7));
  
  return repository.getNutritionHistory(userId, startDate, endDate);
});

// Weekly nutrition averages for Progress tab
final weeklyNutritionAveragesProvider = Provider<Map<String, dynamic>>((ref) {
  final weeklyNutrition = ref.watch(weeklyNutritionProvider).valueOrNull ?? [];
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  
  if (weeklyNutrition.isEmpty) {
    return {
      'avgCalories': 0.0,
      'avgProtein': 0.0,
      'avgCarbs': 0.0,
      'avgFat': 0.0,
      'targetCalories': profile?.dailyCalorieGoal ?? 2000,
      'targetProtein': ((profile?.dailyCalorieGoal ?? 2000) * 0.25 / 4).round(), // 25% of calories from protein
      'targetCarbs': ((profile?.dailyCalorieGoal ?? 2000) * 0.50 / 4).round(), // 50% of calories from carbs
      'targetFat': ((profile?.dailyCalorieGoal ?? 2000) * 0.25 / 9).round(), // 25% of calories from fat
      'daysLogged': 0,
      'daysMetGoal': 0,
      'goalHitRate': 0.0,
    };
  }
  
  final daysWithEntries = weeklyNutrition.where((d) => d.totalCalories > 0).toList();
  final daysLogged = daysWithEntries.length;
  
  if (daysLogged == 0) {
    return {
      'avgCalories': 0.0,
      'avgProtein': 0.0,
      'avgCarbs': 0.0,
      'avgFat': 0.0,
      'targetCalories': profile?.dailyCalorieGoal ?? 2000,
      'targetProtein': ((profile?.dailyCalorieGoal ?? 2000) * 0.25 / 4).round(),
      'targetCarbs': ((profile?.dailyCalorieGoal ?? 2000) * 0.50 / 4).round(),
      'targetFat': ((profile?.dailyCalorieGoal ?? 2000) * 0.25 / 9).round(),
      'daysLogged': 0,
      'daysMetGoal': 0,
      'goalHitRate': 0.0,
    };
  }
  
  final targetCalories = profile?.dailyCalorieGoal ?? 2000;
  
  double totalCalories = 0;
  double totalProtein = 0;
  double totalCarbs = 0;
  double totalFat = 0;
  int daysMetGoal = 0;
  
  for (final day in daysWithEntries) {
    totalCalories += day.totalCalories;
    totalProtein += day.totalProteinG;
    totalCarbs += day.totalCarbsG;
    totalFat += day.totalFatG;
    
    // Count days where calories were within 10% of goal
    final caloriePercentage = day.totalCalories / targetCalories;
    if (caloriePercentage >= 0.9 && caloriePercentage <= 1.1) {
      daysMetGoal++;
    }
  }
  
  return {
    'avgCalories': totalCalories / daysLogged,
    'avgProtein': totalProtein / daysLogged,
    'avgCarbs': totalCarbs / daysLogged,
    'avgFat': totalFat / daysLogged,
    'targetCalories': targetCalories,
    'targetProtein': ((targetCalories) * 0.25 / 4).round(),
    'targetCarbs': ((targetCalories) * 0.50 / 4).round(),
    'targetFat': ((targetCalories) * 0.25 / 9).round(),
    'daysLogged': daysLogged,
    'daysMetGoal': daysMetGoal,
    'goalHitRate': daysLogged > 0 ? (daysMetGoal / daysLogged * 100) : 0.0,
  };
});

// Daily nutrition chart data for last 7 days
final weeklyCaloriesChartProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final weeklyNutrition = ref.watch(weeklyNutritionProvider).valueOrNull ?? [];
  
  // Create a map of date -> nutrition
  final Map<String, DailyNutritionModel> nutritionByDate = {};
  for (final day in weeklyNutrition) {
    final dateKey = '${day.date.year}-${day.date.month}-${day.date.day}';
    nutritionByDate[dateKey] = day;
  }
  
  // Generate last 7 days
  final List<Map<String, dynamic>> chartData = [];
  final now = DateTime.now();
  
  for (int i = 6; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final dateKey = '${date.year}-${date.month}-${date.day}';
    final nutrition = nutritionByDate[dateKey];
    
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    chartData.add({
      'day': weekdays[date.weekday - 1],
      'date': date,
      'calories': nutrition?.totalCalories ?? 0.0,
      'protein': nutrition?.totalProteinG ?? 0.0,
      'carbs': nutrition?.totalCarbsG ?? 0.0,
      'fat': nutrition?.totalFatG ?? 0.0,
    });
  }
  
  return chartData;
});
