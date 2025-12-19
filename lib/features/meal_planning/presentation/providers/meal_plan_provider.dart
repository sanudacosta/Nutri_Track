import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/meal_model.dart';
import '../../data/repositories/meal_plan_repository.dart';
import '../../../shared/presentation/providers/user_provider.dart';

// Repository provider
final mealPlanRepositoryProvider = Provider<MealPlanRepository>((ref) {
  return MealPlanRepository();
});

// Selected date for meal planning
final mealPlanDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

// Saved meals stream
final savedMealsProvider = StreamProvider<List<MealModel>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value([]);
  
  final repository = ref.watch(mealPlanRepositoryProvider);
  return repository.streamMeals(userId);
});

// Favorite meals
final favoriteMealsProvider = FutureProvider<List<MealModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  
  final repository = ref.watch(mealPlanRepositoryProvider);
  return repository.getFavoriteMeals(userId);
});

// Daily meal plan for selected date
final dailyMealPlanProvider = StreamProvider<DailyMealPlan?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final selectedDate = ref.watch(mealPlanDateProvider);
  
  if (userId == null) return Stream.value(null);
  
  final repository = ref.watch(mealPlanRepositoryProvider);
  return repository.streamMealPlanForDate(userId, selectedDate);
});

// Today's meal plan
final todayMealPlanProvider = StreamProvider<DailyMealPlan?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  
  if (userId == null) return Stream.value(null);
  
  final repository = ref.watch(mealPlanRepositoryProvider);
  return repository.streamMealPlanForDate(userId, DateTime.now());
});

// Weekly meal plans
final weeklyMealPlansProvider = FutureProvider<Map<DateTime, DailyMealPlan>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return {};
  
  final repository = ref.watch(mealPlanRepositoryProvider);
  final now = DateTime.now();
  final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
  final endOfWeek = startOfWeek.add(const Duration(days: 6));
  
  return repository.getMealPlansForRange(userId, startOfWeek, endOfWeek);
});

// Meal plan state notifier for mutations
class MealPlanStateNotifier extends StateNotifier<AsyncValue<void>> {
  final MealPlanRepository _repository;
  final String? _userId;

  MealPlanStateNotifier(this._repository, this._userId) 
      : super(const AsyncValue.data(null));

  // Create a new meal
  Future<String?> createMeal(MealModel meal) async {
    if (_userId == null) return null;
    
    try {
      state = const AsyncValue.loading();
      final mealId = await _repository.addMeal(_userId, meal);
      state = const AsyncValue.data(null);
      return mealId;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  // Update a meal
  Future<bool> updateMeal(MealModel meal) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.updateMeal(_userId, meal);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  // Delete a meal
  Future<bool> deleteMeal(String mealId) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.deleteMeal(_userId, mealId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  // Toggle meal favorite
  Future<bool> toggleFavorite(String mealId, bool isFavorite) async {
    if (_userId == null) return false;
    
    try {
      await _repository.toggleMealFavorite(_userId, mealId, isFavorite);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Add meal to daily plan
  Future<bool> addMealToPlan(DateTime date, String mealId, String mealType) async {
    if (_userId == null) return false;
    
    try {
      await _repository.addMealToPlan(_userId, date, mealId, mealType);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Remove meal from daily plan
  Future<bool> removeMealFromPlan(DateTime date, String mealId, String mealType) async {
    if (_userId == null) return false;
    
    try {
      await _repository.removeMealFromPlan(_userId, date, mealId, mealType);
      return true;
    } catch (e) {
      return false;
    }
  }
}

final mealPlanStateProvider = StateNotifierProvider<MealPlanStateNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(mealPlanRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  return MealPlanStateNotifier(repository, userId);
});

// Search meals
final mealSearchQueryProvider = StateProvider<String>((ref) => '');

final mealSearchResultsProvider = FutureProvider<List<MealModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final query = ref.watch(mealSearchQueryProvider);
  
  if (userId == null || query.isEmpty) return [];
  
  final repository = ref.watch(mealPlanRepositoryProvider);
  return repository.searchMeals(userId, query);
});
