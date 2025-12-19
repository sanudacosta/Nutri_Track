import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_entry_model.dart';
import '../models/daily_nutrition_model.dart';

class NutritionRepository {
  final FirebaseFirestore _firestore;

  NutritionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection references
  CollectionReference<Map<String, dynamic>> _foodEntriesCollection(
          String userId) =>
      _firestore.collection('users').doc(userId).collection('food_entries');

  CollectionReference<Map<String, dynamic>> _dailyNutritionCollection(
          String userId) =>
      _firestore.collection('users').doc(userId).collection('daily_nutrition');

  // Helper to get date string for daily document
  String _dateToString(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  // ==================== Food Entries ====================

  // Add food entry
  Future<String> addFoodEntry(String userId, FoodEntryModel entry) async {
    final docRef = await _foodEntriesCollection(userId).add(entry.toFirestore());
    
    // Update daily nutrition totals
    await _updateDailyNutrition(userId, entry.loggedAt, entry);
    
    return docRef.id;
  }

  // Get food entries for a specific date
  Future<List<FoodEntryModel>> getFoodEntriesForDate(
      String userId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _foodEntriesCollection(userId)
        .where('loggedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('loggedAt', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('loggedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => FoodEntryModel.fromFirestore(doc)).toList();
  }

  // Stream food entries for a specific date
  Stream<List<FoodEntryModel>> streamFoodEntriesForDate(
      String userId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _foodEntriesCollection(userId)
        .where('loggedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('loggedAt', isLessThan: Timestamp.fromDate(endOfDay))
        .orderBy('loggedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => FoodEntryModel.fromFirestore(doc)).toList());
  }

  // Get food entries by meal type for a date
  Future<List<FoodEntryModel>> getFoodEntriesByMealType(
      String userId, DateTime date, MealType mealType) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _foodEntriesCollection(userId)
        .where('loggedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('loggedAt', isLessThan: Timestamp.fromDate(endOfDay))
        .where('mealType', isEqualTo: mealType.value)
        .orderBy('loggedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => FoodEntryModel.fromFirestore(doc)).toList();
  }

  // Update food entry
  Future<void> updateFoodEntry(String userId, FoodEntryModel entry) async {
    await _foodEntriesCollection(userId).doc(entry.id).update(entry.toFirestore());
    // Recalculate daily nutrition
    await _recalculateDailyNutrition(userId, entry.loggedAt);
  }

  // Delete food entry
  Future<void> deleteFoodEntry(
      String userId, String entryId, DateTime date) async {
    await _foodEntriesCollection(userId).doc(entryId).delete();
    // Recalculate daily nutrition
    await _recalculateDailyNutrition(userId, date);
  }

  // Get favorite foods
  Future<List<FoodEntryModel>> getFavoriteFoods(String userId) async {
    final snapshot = await _foodEntriesCollection(userId)
        .where('isFavorite', isEqualTo: true)
        .limit(50)
        .get();

    return snapshot.docs.map((doc) => FoodEntryModel.fromFirestore(doc)).toList();
  }

  // Toggle favorite
  Future<void> toggleFavorite(String userId, String entryId, bool isFavorite) async {
    await _foodEntriesCollection(userId)
        .doc(entryId)
        .update({'isFavorite': isFavorite});
  }

  // Search recent foods
  Future<List<FoodEntryModel>> searchRecentFoods(
      String userId, String query) async {
    final snapshot = await _foodEntriesCollection(userId)
        .orderBy('loggedAt', descending: true)
        .limit(100)
        .get();

    final entries = snapshot.docs
        .map((doc) => FoodEntryModel.fromFirestore(doc))
        .where((entry) =>
            entry.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return entries;
  }

  // ==================== Daily Nutrition ====================

  // Get daily nutrition
  Future<DailyNutritionModel?> getDailyNutrition(
      String userId, DateTime date) async {
    final dateStr = _dateToString(date);
    final doc = await _dailyNutritionCollection(userId).doc(dateStr).get();

    if (doc.exists) {
      return DailyNutritionModel.fromFirestore(doc);
    }
    return null;
  }

  // Stream daily nutrition
  Stream<DailyNutritionModel?> streamDailyNutrition(
      String userId, DateTime date) {
    final dateStr = _dateToString(date);
    return _dailyNutritionCollection(userId).doc(dateStr).snapshots().map((doc) {
      if (doc.exists) {
        return DailyNutritionModel.fromFirestore(doc);
      }
      return null;
    });
  }

  // Get nutrition history for date range
  Future<List<DailyNutritionModel>> getNutritionHistory(
      String userId, DateTime startDate, DateTime endDate) async {
    final snapshot = await _dailyNutritionCollection(userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => DailyNutritionModel.fromFirestore(doc))
        .toList();
  }

  // Update water intake
  Future<void> updateWaterIntake(
      String userId, DateTime date, int waterMl) async {
    final dateStr = _dateToString(date);
    await _dailyNutritionCollection(userId).doc(dateStr).set({
      'waterIntakeMl': waterMl,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  // Add water intake
  Future<void> addWaterIntake(
      String userId, DateTime date, int amountMl) async {
    final dateStr = _dateToString(date);
    await _dailyNutritionCollection(userId).doc(dateStr).set({
      'userId': userId,
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'waterIntakeMl': FieldValue.increment(amountMl),
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  // ==================== Private Helpers ====================

  // Update daily nutrition when food is added
  Future<void> _updateDailyNutrition(
      String userId, DateTime date, FoodEntryModel entry) async {
    final dateStr = _dateToString(date);
    await _dailyNutritionCollection(userId).doc(dateStr).set({
      'userId': userId,
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'totalCalories': FieldValue.increment(entry.calories),
      'totalProteinG': FieldValue.increment(entry.proteinG),
      'totalCarbsG': FieldValue.increment(entry.carbsG),
      'totalFatG': FieldValue.increment(entry.fatG),
      'totalFiberG': FieldValue.increment(entry.fiberG ?? 0),
      'totalSugarG': FieldValue.increment(entry.sugarG ?? 0),
      'totalSodiumMg': FieldValue.increment(entry.sodiumMg ?? 0),
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  // Recalculate daily nutrition from scratch
  Future<void> _recalculateDailyNutrition(String userId, DateTime date) async {
    final entries = await getFoodEntriesForDate(userId, date);

    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;
    double totalFiber = 0;
    double totalSugar = 0;
    double totalSodium = 0;

    for (final entry in entries) {
      totalCalories += entry.calories;
      totalProtein += entry.proteinG;
      totalCarbs += entry.carbsG;
      totalFat += entry.fatG;
      totalFiber += entry.fiberG ?? 0;
      totalSugar += entry.sugarG ?? 0;
      totalSodium += entry.sodiumMg ?? 0;
    }

    final dateStr = _dateToString(date);
    await _dailyNutritionCollection(userId).doc(dateStr).set({
      'userId': userId,
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'totalCalories': totalCalories,
      'totalProteinG': totalProtein,
      'totalCarbsG': totalCarbs,
      'totalFatG': totalFat,
      'totalFiberG': totalFiber,
      'totalSugarG': totalSugar,
      'totalSodiumMg': totalSodium,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }
}
