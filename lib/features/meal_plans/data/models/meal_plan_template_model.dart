import 'package:cloud_firestore/cloud_firestore.dart';

enum MealPlanCategory {
  muscleBuilding,
  weightLoss,
  maintainWeight,
  keto,
  vegetarian,
  heartHealthy,
}

extension MealPlanCategoryExtension on MealPlanCategory {
  String get displayName {
    switch (this) {
      case MealPlanCategory.muscleBuilding:
        return 'Muscle Building';
      case MealPlanCategory.weightLoss:
        return 'Weight Loss';
      case MealPlanCategory.maintainWeight:
        return 'Maintain Weight';
      case MealPlanCategory.keto:
        return 'Keto / Low Carb';
      case MealPlanCategory.vegetarian:
        return 'Vegetarian';
      case MealPlanCategory.heartHealthy:
        return 'Heart Healthy';
    }
  }

  String get description {
    switch (this) {
      case MealPlanCategory.muscleBuilding:
        return 'High protein meals for muscle growth and strength';
      case MealPlanCategory.weightLoss:
        return 'Calorie-controlled meals for healthy weight loss';
      case MealPlanCategory.maintainWeight:
        return 'Balanced nutrition to maintain your current weight';
      case MealPlanCategory.keto:
        return 'High fat, very low carb meals for ketosis';
      case MealPlanCategory.vegetarian:
        return 'Nutritious plant-based meal options';
      case MealPlanCategory.heartHealthy:
        return 'Low sodium, healthy fats for heart health';
    }
  }

  String get icon {
    switch (this) {
      case MealPlanCategory.muscleBuilding:
        return '💪';
      case MealPlanCategory.weightLoss:
        return '🏃';
      case MealPlanCategory.maintainWeight:
        return '⚖️';
      case MealPlanCategory.keto:
        return '🥑';
      case MealPlanCategory.vegetarian:
        return '🥗';
      case MealPlanCategory.heartHealthy:
        return '❤️';
    }
  }

  static MealPlanCategory fromString(String value) {
    switch (value) {
      case 'muscle_building':
        return MealPlanCategory.muscleBuilding;
      case 'weight_loss':
        return MealPlanCategory.weightLoss;
      case 'maintain_weight':
        return MealPlanCategory.maintainWeight;
      case 'keto':
        return MealPlanCategory.keto;
      case 'vegetarian':
        return MealPlanCategory.vegetarian;
      case 'heart_healthy':
        return MealPlanCategory.heartHealthy;
      default:
        return MealPlanCategory.maintainWeight;
    }
  }

  String toFirestore() {
    switch (this) {
      case MealPlanCategory.muscleBuilding:
        return 'muscle_building';
      case MealPlanCategory.weightLoss:
        return 'weight_loss';
      case MealPlanCategory.maintainWeight:
        return 'maintain_weight';
      case MealPlanCategory.keto:
        return 'keto';
      case MealPlanCategory.vegetarian:
        return 'vegetarian';
      case MealPlanCategory.heartHealthy:
        return 'heart_healthy';
    }
  }
}

class TemplateMeal {
  final String day; // monday, tuesday, etc.
  final String mealType; // breakfast, lunch, dinner, snack
  final String name;
  final String? description;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final List<String> ingredients;
  final String? imageUrl;

  TemplateMeal({
    required this.day,
    required this.mealType,
    required this.name,
    this.description,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.ingredients,
    this.imageUrl,
  });

  factory TemplateMeal.fromMap(Map<String, dynamic> data) {
    return TemplateMeal(
      day: data['day'] ?? 'monday',
      mealType: data['mealType'] ?? 'breakfast',
      name: data['name'] ?? '',
      description: data['description'],
      calories: (data['calories'] ?? 0).toDouble(),
      proteinG: (data['proteinG'] ?? 0).toDouble(),
      carbsG: (data['carbsG'] ?? 0).toDouble(),
      fatG: (data['fatG'] ?? 0).toDouble(),
      ingredients: List<String>.from(data['ingredients'] ?? []),
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'mealType': mealType,
      'name': name,
      'description': description,
      'calories': calories,
      'proteinG': proteinG,
      'carbsG': carbsG,
      'fatG': fatG,
      'ingredients': ingredients,
      'imageUrl': imageUrl,
    };
  }
}

class MealPlanTemplateModel {
  final String id;
  final String name;
  final String description;
  final MealPlanCategory category;
  final String? imageUrl;
  final int totalDays;
  final double avgCalories;
  final double avgProteinG;
  final double avgCarbsG;
  final double avgFatG;
  final List<TemplateMeal> meals;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  MealPlanTemplateModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.imageUrl,
    this.totalDays = 7,
    required this.avgCalories,
    required this.avgProteinG,
    required this.avgCarbsG,
    required this.avgFatG,
    required this.meals,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory MealPlanTemplateModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MealPlanTemplateModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: MealPlanCategoryExtension.fromString(data['category'] ?? 'maintain_weight'),
      imageUrl: data['imageUrl'],
      totalDays: data['totalDays'] ?? 7,
      avgCalories: (data['avgCalories'] ?? 0).toDouble(),
      avgProteinG: (data['avgProteinG'] ?? 0).toDouble(),
      avgCarbsG: (data['avgCarbsG'] ?? 0).toDouble(),
      avgFatG: (data['avgFatG'] ?? 0).toDouble(),
      meals: (data['meals'] as List<dynamic>?)
              ?.map((m) => TemplateMeal.fromMap(m as Map<String, dynamic>))
              .toList() ??
          [],
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'category': category.toFirestore(),
      'imageUrl': imageUrl,
      'totalDays': totalDays,
      'avgCalories': avgCalories,
      'avgProteinG': avgProteinG,
      'avgCarbsG': avgCarbsG,
      'avgFatG': avgFatG,
      'meals': meals.map((m) => m.toMap()).toList(),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Get meals for a specific day
  List<TemplateMeal> getMealsForDay(String day) {
    return meals.where((m) => m.day.toLowerCase() == day.toLowerCase()).toList();
  }

  // Get daily totals for a specific day
  Map<String, double> getDayTotals(String day) {
    final dayMeals = getMealsForDay(day);
    double calories = 0, protein = 0, carbs = 0, fat = 0;
    for (final meal in dayMeals) {
      calories += meal.calories;
      protein += meal.proteinG;
      carbs += meal.carbsG;
      fat += meal.fatG;
    }
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }
}

// User's subscription to a meal plan
class UserMealPlanSubscription {
  final String id;
  final String oduserId;
  final String templateId;
  final String templateName;
  final MealPlanCategory category;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final bool autoRenew;
  final DateTime createdAt;

  UserMealPlanSubscription({
    required this.id,
    required this.oduserId,
    required this.templateId,
    required this.templateName,
    required this.category,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.autoRenew = false,
    required this.createdAt,
  });

  factory UserMealPlanSubscription.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserMealPlanSubscription(
      id: doc.id,
      oduserId: data['userId'] ?? '',
      templateId: data['templateId'] ?? '',
      templateName: data['templateName'] ?? '',
      category: MealPlanCategoryExtension.fromString(data['category'] ?? 'maintain_weight'),
      startDate: data['startDate'] != null
          ? (data['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      endDate: data['endDate'] != null
          ? (data['endDate'] as Timestamp).toDate()
          : null,
      isActive: data['isActive'] ?? true,
      autoRenew: data['autoRenew'] ?? false,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': oduserId,
      'templateId': templateId,
      'templateName': templateName,
      'category': category.toFirestore(),
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'isActive': isActive,
      'autoRenew': autoRenew,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
