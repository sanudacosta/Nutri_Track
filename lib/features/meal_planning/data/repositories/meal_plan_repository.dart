import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_model.dart';

class MealPlanRepository {
  final FirebaseFirestore _firestore;

  MealPlanRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection reference
  CollectionReference<Map<String, dynamic>> _mealsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('meals');

  CollectionReference<Map<String, dynamic>> _mealPlansCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('meal_plans');

  // ==================== Saved Meals ====================

  // Add meal
  Future<String> addMeal(String userId, MealModel meal) async {
    final docRef = await _mealsCollection(userId).add(meal.toFirestore());
    return docRef.id;
  }

  // Get all meals
  Future<List<MealModel>> getMeals(String userId) async {
    final snapshot = await _mealsCollection(userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => MealModel.fromFirestore(doc)).toList();
  }

  // Stream meals
  Stream<List<MealModel>> streamMeals(String userId) {
    return _mealsCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MealModel.fromFirestore(doc)).toList());
  }

  // Get meal by ID
  Future<MealModel?> getMeal(String userId, String mealId) async {
    final doc = await _mealsCollection(userId).doc(mealId).get();
    if (doc.exists) {
      return MealModel.fromFirestore(doc);
    }
    return null;
  }

  // Get favorite meals
  Future<List<MealModel>> getFavoriteMeals(String userId) async {
    final snapshot = await _mealsCollection(userId)
        .where('isFavorite', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => MealModel.fromFirestore(doc)).toList();
  }

  // Update meal
  Future<void> updateMeal(String userId, MealModel meal) async {
    await _mealsCollection(userId).doc(meal.id).update(meal.toFirestore());
  }

  // Toggle favorite
  Future<void> toggleMealFavorite(
      String userId, String mealId, bool isFavorite) async {
    await _mealsCollection(userId).doc(mealId).update({
      'isFavorite': isFavorite,
      'updatedAt': Timestamp.now(),
    });
  }

  // Delete meal
  Future<void> deleteMeal(String userId, String mealId) async {
    await _mealsCollection(userId).doc(mealId).delete();
  }

  // Search meals
  Future<List<MealModel>> searchMeals(String userId, String query) async {
    final snapshot = await _mealsCollection(userId)
        .orderBy('name')
        .get();

    return snapshot.docs
        .map((doc) => MealModel.fromFirestore(doc))
        .where((meal) => meal.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // ==================== Daily Meal Plans ====================

  // Get meal plan for a specific date
  Future<DailyMealPlan?> getMealPlanForDate(
      String userId, DateTime date) async {
    final dateStr = _dateToString(date);
    final doc = await _mealPlansCollection(userId).doc(dateStr).get();

    if (doc.exists) {
      return DailyMealPlan.fromFirestore(doc);
    }
    return null;
  }

  // Stream meal plan for a specific date
  Stream<DailyMealPlan?> streamMealPlanForDate(String userId, DateTime date) {
    final dateStr = _dateToString(date);
    return _mealPlansCollection(userId).doc(dateStr).snapshots().map((doc) {
      if (doc.exists) {
        return DailyMealPlan.fromFirestore(doc);
      }
      return null;
    });
  }

  // Set meal plan for a date
  Future<void> setMealPlanForDate(
      String userId, DateTime date, DailyMealPlan plan) async {
    final dateStr = _dateToString(date);
    await _mealPlansCollection(userId).doc(dateStr).set(plan.toFirestore());
  }

  // Add meal to plan
  Future<void> addMealToPlan(
      String userId, DateTime date, String mealId, String mealType) async {
    final dateStr = _dateToString(date);
    await _mealPlansCollection(userId).doc(dateStr).set({
      mealType: FieldValue.arrayUnion([mealId]),
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  // Remove meal from plan
  Future<void> removeMealFromPlan(
      String userId, DateTime date, String mealId, String mealType) async {
    final dateStr = _dateToString(date);
    await _mealPlansCollection(userId).doc(dateStr).update({
      mealType: FieldValue.arrayRemove([mealId]),
      'updatedAt': Timestamp.now(),
    });
  }

  // Get meal plans for date range (week view)
  Future<Map<DateTime, DailyMealPlan>> getMealPlansForRange(
      String userId, DateTime startDate, DateTime endDate) async {
    final snapshot = await _mealPlansCollection(userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .get();

    final Map<DateTime, DailyMealPlan> plans = {};
    for (final doc in snapshot.docs) {
      final plan = DailyMealPlan.fromFirestore(doc);
      plans[plan.date] = plan;
    }
    return plans;
  }

  // Helper to get date string
  String _dateToString(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

// Daily meal plan model
class DailyMealPlan {
  final String id;
  final DateTime date;
  final List<String> breakfastMealIds;
  final List<String> lunchMealIds;
  final List<String> dinnerMealIds;
  final List<String> snackMealIds;
  final DateTime updatedAt;

  DailyMealPlan({
    required this.id,
    required this.date,
    this.breakfastMealIds = const [],
    this.lunchMealIds = const [],
    this.dinnerMealIds = const [],
    this.snackMealIds = const [],
    required this.updatedAt,
  });

  factory DailyMealPlan.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailyMealPlan(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      breakfastMealIds: List<String>.from(data['breakfast'] ?? []),
      lunchMealIds: List<String>.from(data['lunch'] ?? []),
      dinnerMealIds: List<String>.from(data['dinner'] ?? []),
      snackMealIds: List<String>.from(data['snack'] ?? []),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'breakfast': breakfastMealIds,
      'lunch': lunchMealIds,
      'dinner': dinnerMealIds,
      'snack': snackMealIds,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  List<String> get allMealIds => [
        ...breakfastMealIds,
        ...lunchMealIds,
        ...dinnerMealIds,
        ...snackMealIds,
      ];

  int get totalMeals => allMealIds.length;
}
