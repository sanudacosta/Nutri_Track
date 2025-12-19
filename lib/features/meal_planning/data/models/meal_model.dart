import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../nutrition/data/models/food_entry_model.dart';

class MealModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final MealType mealType;
  final List<MealFoodItem> foods;
  final double totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final String? imageUrl;
  final bool isFavorite;
  final int? scheduledWeekday; // 1=Mon, 2=Tue, 3=Wed, 4=Thu, 5=Fri, 6=Sat, 7=Sun
  final DateTime createdAt;
  final DateTime updatedAt;

  MealModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.mealType,
    required this.foods,
    required this.totalCalories,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatG,
    this.imageUrl,
    this.isFavorite = false,
    this.scheduledWeekday,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MealModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MealModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'],
      mealType: MealTypeExtension.fromString(data['mealType'] ?? 'snack'),
      foods: (data['foods'] as List<dynamic>?)
              ?.map((f) => MealFoodItem.fromMap(f as Map<String, dynamic>))
              .toList() ??
          [],
      totalCalories: (data['totalCalories'] ?? 0).toDouble(),
      totalProteinG: (data['totalProteinG'] ?? 0).toDouble(),
      totalCarbsG: (data['totalCarbsG'] ?? 0).toDouble(),
      totalFatG: (data['totalFatG'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'],
      isFavorite: data['isFavorite'] ?? false,
      scheduledWeekday: data['scheduledWeekday'] as int?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'description': description,
      'mealType': mealType.value,
      'foods': foods.map((f) => f.toMap()).toList(),
      'totalCalories': totalCalories,
      'totalProteinG': totalProteinG,
      'totalCarbsG': totalCarbsG,
      'totalFatG': totalFatG,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
      'scheduledWeekday': scheduledWeekday,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  MealModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    MealType? mealType,
    List<MealFoodItem>? foods,
    double? totalCalories,
    double? totalProteinG,
    double? totalCarbsG,
    double? totalFatG,
    String? imageUrl,
    bool? isFavorite,
    int? scheduledWeekday,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MealModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      mealType: mealType ?? this.mealType,
      foods: foods ?? this.foods,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProteinG: totalProteinG ?? this.totalProteinG,
      totalCarbsG: totalCarbsG ?? this.totalCarbsG,
      totalFatG: totalFatG ?? this.totalFatG,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      scheduledWeekday: scheduledWeekday ?? this.scheduledWeekday,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MealFoodItem {
  final String name;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double servingSize;
  final String servingUnit;

  MealFoodItem({
    required this.name,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.servingSize,
    required this.servingUnit,
  });

  factory MealFoodItem.fromMap(Map<String, dynamic> map) {
    return MealFoodItem(
      name: map['name'] ?? '',
      calories: (map['calories'] ?? 0).toDouble(),
      proteinG: (map['proteinG'] ?? 0).toDouble(),
      carbsG: (map['carbsG'] ?? 0).toDouble(),
      fatG: (map['fatG'] ?? 0).toDouble(),
      servingSize: (map['servingSize'] ?? 1).toDouble(),
      servingUnit: map['servingUnit'] ?? 'g',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'calories': calories,
      'proteinG': proteinG,
      'carbsG': carbsG,
      'fatG': fatG,
      'servingSize': servingSize,
      'servingUnit': servingUnit,
    };
  }
}
