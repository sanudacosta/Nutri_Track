import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/meal_plan_template_model.dart';
import '../../data/repositories/meal_plan_template_repository.dart';
import '../../../shared/providers/auth_providers.dart';

// Current user ID provider
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  return authState.value?.uid;
});

// Repository provider
final mealPlanTemplateRepositoryProvider = Provider<MealPlanTemplateRepository>((ref) {
  return MealPlanTemplateRepository();
});

// All templates provider
final allTemplatesProvider = FutureProvider<List<MealPlanTemplateModel>>((ref) async {
  final repository = ref.watch(mealPlanTemplateRepositoryProvider);
  return repository.getAllTemplates();
});

// Templates by category provider
final templatesByCategoryProvider = FutureProvider.family<List<MealPlanTemplateModel>, MealPlanCategory>(
  (ref, category) async {
    final repository = ref.watch(mealPlanTemplateRepositoryProvider);
    return repository.getTemplatesByCategory(category);
  },
);

// Single template provider
final templateByIdProvider = FutureProvider.family<MealPlanTemplateModel?, String>(
  (ref, templateId) async {
    final repository = ref.watch(mealPlanTemplateRepositoryProvider);
    return repository.getTemplate(templateId);
  },
);

// User's active subscription
final activeSubscriptionProvider = StreamProvider<UserMealPlanSubscription?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  
  final repository = ref.watch(mealPlanTemplateRepositoryProvider);
  return repository.streamActiveSubscription(userId);
});

// State notifier for meal plan actions
class MealPlanActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final MealPlanTemplateRepository _repository;
  final String? _userId;

  MealPlanActionsNotifier(this._repository, this._userId) : super(const AsyncValue.data(null));

  Future<bool> copyToPlan(MealPlanTemplateModel template) async {
    if (_userId == null) return false;
    
    state = const AsyncValue.loading();
    try {
      await _repository.copyTemplateToPlan(_userId, template);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> subscribe(MealPlanTemplateModel template, {bool autoRenew = true}) async {
    if (_userId == null) return false;
    
    state = const AsyncValue.loading();
    try {
      await _repository.subscribeToTemplate(_userId, template, autoRenew: autoRenew);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> unsubscribe(String subscriptionId, {bool clearMeals = false}) async {
    if (_userId == null) return false;
    
    state = const AsyncValue.loading();
    try {
      await _repository.unsubscribe(_userId, subscriptionId, clearMeals: clearMeals);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final mealPlanActionsProvider = StateNotifierProvider<MealPlanActionsNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(mealPlanTemplateRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  return MealPlanActionsNotifier(repository, userId);
});

// Categories with count
final categoriesWithCountProvider = FutureProvider<Map<MealPlanCategory, int>>((ref) async {
  final templates = await ref.watch(allTemplatesProvider.future);
  final counts = <MealPlanCategory, int>{};
  
  for (final category in MealPlanCategory.values) {
    counts[category] = templates.where((t) => t.category == category).length;
  }
  
  return counts;
});
