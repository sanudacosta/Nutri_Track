import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final DateTime? dateOfBirth;
  final String? gender;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final int? dailyCalorieGoal;
  final int? proteinGoalG;
  final int? carbsGoalG;
  final int? fatGoalG;
  final String? activityLevel; // sedentary, light, moderate, active, very_active
  final String? weightGoal; // lose, maintain, gain
  final List<String>? dietaryPreferences; // vegetarian, vegan, gluten_free, dairy_free, etc.
  final List<String>? allergies;
  final bool onboardingCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfileModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.dateOfBirth,
    this.gender,
    this.heightCm,
    this.currentWeightKg,
    this.targetWeightKg,
    this.dailyCalorieGoal,
    this.proteinGoalG,
    this.carbsGoalG,
    this.fatGoalG,
    this.activityLevel,
    this.weightGoal,
    this.dietaryPreferences,
    this.allergies,
    this.onboardingCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfileModel(
      id: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      dateOfBirth: data['dateOfBirth'] != null 
          ? (data['dateOfBirth'] as Timestamp).toDate() 
          : null,
      gender: data['gender'] as String?,
      heightCm: data['heightCm']?.toDouble(),
      currentWeightKg: data['currentWeightKg']?.toDouble(),
      targetWeightKg: data['targetWeightKg']?.toDouble(),
      dailyCalorieGoal: data['dailyCalorieGoal'] as int?,
      proteinGoalG: data['proteinGoalG'] as int?,
      carbsGoalG: data['carbsGoalG'] as int?,
      fatGoalG: data['fatGoalG'] as int?,
      activityLevel: data['activityLevel'] as String?,
      weightGoal: data['weightGoal'] as String?,
      dietaryPreferences: data['dietaryPreferences'] != null 
          ? List<String>.from(data['dietaryPreferences']) 
          : null,
      allergies: data['allergies'] != null 
          ? List<String>.from(data['allergies']) 
          : null,
      onboardingCompleted: data['onboardingCompleted'] as bool? ?? false,
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'gender': gender,
      'heightCm': heightCm,
      'currentWeightKg': currentWeightKg,
      'targetWeightKg': targetWeightKg,
      'dailyCalorieGoal': dailyCalorieGoal,
      'proteinGoalG': proteinGoalG,
      'carbsGoalG': carbsGoalG,
      'fatGoalG': fatGoalG,
      'activityLevel': activityLevel,
      'weightGoal': weightGoal,
      'dietaryPreferences': dietaryPreferences,
      'allergies': allergies,
      'onboardingCompleted': onboardingCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  UserProfileModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? dateOfBirth,
    String? gender,
    double? heightCm,
    double? currentWeightKg,
    double? targetWeightKg,
    int? dailyCalorieGoal,
    int? proteinGoalG,
    int? carbsGoalG,
    int? fatGoalG,
    String? activityLevel,
    String? weightGoal,
    List<String>? dietaryPreferences,
    List<String>? allergies,
    bool? onboardingCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      proteinGoalG: proteinGoalG ?? this.proteinGoalG,
      carbsGoalG: carbsGoalG ?? this.carbsGoalG,
      fatGoalG: fatGoalG ?? this.fatGoalG,
      activityLevel: activityLevel ?? this.activityLevel,
      weightGoal: weightGoal ?? this.weightGoal,
      dietaryPreferences: dietaryPreferences ?? this.dietaryPreferences,
      allergies: allergies ?? this.allergies,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
