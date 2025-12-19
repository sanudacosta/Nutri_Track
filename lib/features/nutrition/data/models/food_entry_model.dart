import 'package:cloud_firestore/cloud_firestore.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

extension MealTypeExtension on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  String get value {
    return name;
  }

  static MealType fromString(String value) {
    return MealType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MealType.snack,
    );
  }
}

class FoodEntryModel {
  final String id;
  final String userId;
  final String name;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final double? sugarG;
  final double? sodiumMg;
  final double servingSize;
  final String servingUnit; // g, ml, cup, piece, etc.
  final MealType mealType;
  final DateTime loggedAt;
  final String? notes;
  final String? barcode;
  final bool isFavorite;
  final DateTime createdAt;

  FoodEntryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG,
    this.sugarG,
    this.sodiumMg,
    required this.servingSize,
    required this.servingUnit,
    required this.mealType,
    required this.loggedAt,
    this.notes,
    this.barcode,
    this.isFavorite = false,
    required this.createdAt,
  });

  factory FoodEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FoodEntryModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      calories: (data['calories'] ?? 0).toDouble(),
      proteinG: (data['proteinG'] ?? 0).toDouble(),
      carbsG: (data['carbsG'] ?? 0).toDouble(),
      fatG: (data['fatG'] ?? 0).toDouble(),
      fiberG: data['fiberG']?.toDouble(),
      sugarG: data['sugarG']?.toDouble(),
      sodiumMg: data['sodiumMg']?.toDouble(),
      servingSize: (data['servingSize'] ?? 1).toDouble(),
      servingUnit: data['servingUnit'] ?? 'g',
      mealType: MealTypeExtension.fromString(data['mealType'] ?? 'snack'),
      loggedAt: (data['loggedAt'] as Timestamp).toDate(),
      notes: data['notes'],
      barcode: data['barcode'],
      isFavorite: data['isFavorite'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'calories': calories,
      'proteinG': proteinG,
      'carbsG': carbsG,
      'fatG': fatG,
      'fiberG': fiberG,
      'sugarG': sugarG,
      'sodiumMg': sodiumMg,
      'servingSize': servingSize,
      'servingUnit': servingUnit,
      'mealType': mealType.value,
      'loggedAt': Timestamp.fromDate(loggedAt),
      'notes': notes,
      'barcode': barcode,
      'isFavorite': isFavorite,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  FoodEntryModel copyWith({
    String? id,
    String? userId,
    String? name,
    double? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    double? sugarG,
    double? sodiumMg,
    double? servingSize,
    String? servingUnit,
    MealType? mealType,
    DateTime? loggedAt,
    String? notes,
    String? barcode,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return FoodEntryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      sugarG: sugarG ?? this.sugarG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
      mealType: mealType ?? this.mealType,
      loggedAt: loggedAt ?? this.loggedAt,
      notes: notes ?? this.notes,
      barcode: barcode ?? this.barcode,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
