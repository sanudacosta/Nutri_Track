import 'package:cloud_firestore/cloud_firestore.dart';

class DailyNutritionModel {
  final String id;
  final String oduserId;
  final DateTime date;
  final double totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final double? totalFiberG;
  final double? totalSugarG;
  final int calorieGoal;
  final int proteinGoalG;
  final int carbsGoalG;
  final int fatGoalG;
  final double waterMl;
  final double waterGoalMl;
  final DateTime updatedAt;

  DailyNutritionModel({
    required this.id,
    required this.oduserId,
    required this.date,
    this.totalCalories = 0,
    this.totalProteinG = 0,
    this.totalCarbsG = 0,
    this.totalFatG = 0,
    this.totalFiberG,
    this.totalSugarG,
    required this.calorieGoal,
    required this.proteinGoalG,
    required this.carbsGoalG,
    required this.fatGoalG,
    this.waterMl = 0,
    this.waterGoalMl = 2000,
    required this.updatedAt,
  });

  double get caloriesRemaining => calorieGoal - totalCalories;
  double get calorieProgress => totalCalories / calorieGoal;
  double get proteinProgress => totalProteinG / proteinGoalG;
  double get carbsProgress => totalCarbsG / carbsGoalG;
  double get fatProgress => totalFatG / fatGoalG;
  double get waterProgress => waterMl / waterGoalMl;

  factory DailyNutritionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Parse date safely - use document ID as fallback (format: YYYY-MM-DD)
    DateTime parsedDate;
    if (data['date'] != null) {
      parsedDate = (data['date'] as Timestamp).toDate();
    } else {
      // Fallback: parse from document ID
      try {
        final parts = doc.id.split('-');
        parsedDate = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
      } catch (_) {
        parsedDate = DateTime.now();
      }
    }
    
    return DailyNutritionModel(
      id: doc.id,
      oduserId: data['userId'] ?? '',
      date: parsedDate,
      totalCalories: (data['totalCalories'] ?? 0).toDouble(),
      totalProteinG: (data['totalProteinG'] ?? 0).toDouble(),
      totalCarbsG: (data['totalCarbsG'] ?? 0).toDouble(),
      totalFatG: (data['totalFatG'] ?? 0).toDouble(),
      totalFiberG: data['totalFiberG']?.toDouble(),
      totalSugarG: data['totalSugarG']?.toDouble(),
      calorieGoal: data['calorieGoal'] ?? 2000,
      proteinGoalG: data['proteinGoalG'] ?? 120,
      carbsGoalG: data['carbsGoalG'] ?? 250,
      fatGoalG: data['fatGoalG'] ?? 65,
      waterMl: (data['waterIntakeMl'] ?? data['waterMl'] ?? 0).toDouble(),
      waterGoalMl: (data['waterGoalMl'] ?? 2000).toDouble(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': oduserId,
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'totalCalories': totalCalories,
      'totalProteinG': totalProteinG,
      'totalCarbsG': totalCarbsG,
      'totalFatG': totalFatG,
      'totalFiberG': totalFiberG,
      'totalSugarG': totalSugarG,
      'calorieGoal': calorieGoal,
      'proteinGoalG': proteinGoalG,
      'carbsGoalG': carbsGoalG,
      'fatGoalG': fatGoalG,
      'waterIntakeMl': waterMl,
      'waterGoalMl': waterGoalMl,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  DailyNutritionModel copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? totalCalories,
    double? totalProteinG,
    double? totalCarbsG,
    double? totalFatG,
    double? totalFiberG,
    double? totalSugarG,
    int? calorieGoal,
    int? proteinGoalG,
    int? carbsGoalG,
    int? fatGoalG,
    double? waterMl,
    double? waterGoalMl,
    DateTime? updatedAt,
  }) {
    return DailyNutritionModel(
      id: id ?? this.id,
      oduserId: userId ?? this.oduserId,
      date: date ?? this.date,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProteinG: totalProteinG ?? this.totalProteinG,
      totalCarbsG: totalCarbsG ?? this.totalCarbsG,
      totalFatG: totalFatG ?? this.totalFatG,
      totalFiberG: totalFiberG ?? this.totalFiberG,
      totalSugarG: totalSugarG ?? this.totalSugarG,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      proteinGoalG: proteinGoalG ?? this.proteinGoalG,
      carbsGoalG: carbsGoalG ?? this.carbsGoalG,
      fatGoalG: fatGoalG ?? this.fatGoalG,
      waterMl: waterMl ?? this.waterMl,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
