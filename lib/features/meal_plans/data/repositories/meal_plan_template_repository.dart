import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_plan_template_model.dart';
import '../../../meal_planning/data/models/meal_model.dart';
import '../../../nutrition/data/models/food_entry_model.dart';

class MealPlanTemplateRepository {
  final FirebaseFirestore _firestore;

  MealPlanTemplateRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection references
  CollectionReference<Map<String, dynamic>> get _templatesCollection =>
      _firestore.collection('meal_plan_templates');

  CollectionReference<Map<String, dynamic>> _userSubscriptionsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('meal_plan_subscriptions');

  CollectionReference<Map<String, dynamic>> _userMealsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('meals');

  // ==================== Templates ====================

  // Get all active templates
  Future<List<MealPlanTemplateModel>> getAllTemplates() async {
    try {
      final snapshot = await _templatesCollection.get();

      final templates = snapshot.docs
          .map((doc) => MealPlanTemplateModel.fromFirestore(doc))
          .where((template) => template.isActive)
          .toList();
      
      // Sort in memory to avoid composite index requirement
      templates.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return templates;
    } catch (e) {
      // Return empty list if collection doesn't exist or has no documents
      return [];
    }
  }

  // Get templates by category
  Future<List<MealPlanTemplateModel>> getTemplatesByCategory(
      MealPlanCategory category) async {
    try {
      final snapshot = await _templatesCollection.get();

      final templates = snapshot.docs
          .map((doc) => MealPlanTemplateModel.fromFirestore(doc))
          .where((template) => 
              template.category == category && template.isActive)
          .toList();
      
      // Sort in memory to avoid composite index requirement
      templates.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return templates;
    } catch (e) {
      // Return empty list if collection doesn't exist or has no documents
      return [];
    }
  }

  // Get single template
  Future<MealPlanTemplateModel?> getTemplate(String templateId) async {
    final doc = await _templatesCollection.doc(templateId).get();
    if (doc.exists) {
      return MealPlanTemplateModel.fromFirestore(doc);
    }
    return null;
  }

  // Stream templates by category
  Stream<List<MealPlanTemplateModel>> streamTemplatesByCategory(
      MealPlanCategory category) {
    return _templatesCollection
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MealPlanTemplateModel.fromFirestore(doc))
            .where((template) => 
                template.category == category && template.isActive)
            .toList());
  }

  // ==================== User Actions ====================

  // Copy meals from template to user's meal plan (one-time)
  Future<void> copyTemplateToPlan(
    String userId,
    MealPlanTemplateModel template,
  ) async {
    final batch = _firestore.batch();
    final now = DateTime.now();


    for (final meal in template.meals) {
      // Map day name to weekday number
      final weekday = _dayNameToWeekday(meal.day);
      if (weekday == null) continue;

      final docRef = _userMealsCollection(userId).doc();
      
      // Create MealFoodItem list from template meal's ingredients
      final foods = meal.ingredients.map((ingredient) {
        return MealFoodItem(
          name: ingredient,
          servingSize: 1,
          servingUnit: 'serving',
          calories: 0, // Nutrients are in the totals
          proteinG: 0,
          carbsG: 0,
          fatG: 0,
        );
      }).toList();

      final mealModel = MealModel(
        id: docRef.id,
        userId: userId,
        name: meal.name,
        description: meal.description,
        mealType: _stringToMealType(meal.mealType),
        foods: foods,
        totalCalories: meal.calories,
        totalProteinG: meal.proteinG,
        totalCarbsG: meal.carbsG,
        totalFatG: meal.fatG,
        isFavorite: false,
        scheduledWeekday: weekday,
        createdAt: now,
        updatedAt: now,
      );

      batch.set(docRef, mealModel.toFirestore());
    }

    await batch.commit();
  }

  // Subscribe to a meal plan (auto-renew weekly)
  Future<String> subscribeToTemplate(
    String userId,
    MealPlanTemplateModel template, {
    bool autoRenew = true,
  }) async {
    // First, deactivate any existing active subscription
    final existingSubscriptions = await _userSubscriptionsCollection(userId).get();

    final batch = _firestore.batch();
    for (final doc in existingSubscriptions.docs) {
      final data = doc.data();
      if (data['isActive'] == true) {
        batch.update(doc.reference, {'isActive': false});
      }
    }

    // Create new subscription
    final now = DateTime.now();
    final subscription = UserMealPlanSubscription(
      id: '',
      oduserId: userId,
      templateId: template.id,
      templateName: template.name,
      category: template.category,
      startDate: now,
      endDate: autoRenew ? null : now.add(const Duration(days: 7)),
      isActive: true,
      autoRenew: autoRenew,
      createdAt: now,
    );

    final docRef = _userSubscriptionsCollection(userId).doc();
    batch.set(docRef, subscription.toFirestore());
    await batch.commit();

    // Copy meals to plan
    await copyTemplateToPlan(userId, template);

    return docRef.id;
  }

  // Unsubscribe from meal plan
  Future<void> unsubscribe(String userId, String subscriptionId, {bool clearMeals = false}) async {
    await _userSubscriptionsCollection(userId).doc(subscriptionId).update({
      'isActive': false,
      'endDate': Timestamp.now(),
    });

    // Optionally clear all meals from the plan
    if (clearMeals) {
      await clearUserMeals(userId);
    }
  }

  // Clear all meals from user's meal plan
  Future<void> clearUserMeals(String userId) async {
    final snapshot = await _userMealsCollection(userId).get();
    final batch = _firestore.batch();
    
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    
    await batch.commit();
  }

  // Get user's active subscription
  Future<UserMealPlanSubscription?> getActiveSubscription(String userId) async {
    final snapshot = await _userSubscriptionsCollection(userId).get();

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (data['isActive'] == true) {
        return UserMealPlanSubscription.fromFirestore(doc);
      }
    }
    return null;
  }

  // Stream user's active subscription
  Stream<UserMealPlanSubscription?> streamActiveSubscription(String userId) {
    return _userSubscriptionsCollection(userId)
        .snapshots()
        .map((snapshot) {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['isActive'] == true) {
          return UserMealPlanSubscription.fromFirestore(doc);
        }
      }
      return null;
    });
  }

  // ==================== Admin Methods (for seeding) ====================

  // Add a new template
  Future<String> addTemplate(MealPlanTemplateModel template) async {
    final docRef = await _templatesCollection.add(template.toFirestore());
    return docRef.id;
  }

  // Update template
  Future<void> updateTemplate(String templateId, Map<String, dynamic> updates) async {
    await _templatesCollection.doc(templateId).update(updates);
  }

  // Delete template (soft delete)
  Future<void> deleteTemplate(String templateId) async {
    await _templatesCollection.doc(templateId).update({'isActive': false});
  }

  // ==================== Helpers ====================

  MealType _stringToMealType(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'dinner':
        return MealType.dinner;
      case 'snack':
        return MealType.snack;
      default:
        return MealType.breakfast;
    }
  }

  int? _dayNameToWeekday(String dayName) {
    switch (dayName.toLowerCase()) {
      case 'monday':
        return 1;
      case 'tuesday':
        return 2;
      case 'wednesday':
        return 3;
      case 'thursday':
        return 4;
      case 'friday':
        return 5;
      case 'saturday':
        return 6;
      case 'sunday':
        return 7;
      default:
        return null;
    }
  }
}
