import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  UserRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // Collection reference
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Create user profile
  Future<void> createUserProfile(UserProfileModel profile) async {
    await _usersCollection.doc(profile.id).set(profile.toFirestore());
  }

  // Get user profile
  Future<UserProfileModel?> getUserProfile(String userId) async {
    final doc = await _usersCollection.doc(userId).get();
    if (doc.exists) {
      return UserProfileModel.fromFirestore(doc);
    }
    return null;
  }

  // Get current user profile
  Future<UserProfileModel?> getCurrentUserProfile() async {
    if (currentUserId == null) return null;
    return getUserProfile(currentUserId!);
  }

  // Stream user profile for real-time updates
  Stream<UserProfileModel?> streamUserProfile(String userId) {
    return _usersCollection.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserProfileModel.fromFirestore(doc);
      }
      return null;
    });
  }

  // Stream current user profile
  Stream<UserProfileModel?> streamCurrentUserProfile() {
    if (currentUserId == null) {
      return Stream.value(null);
    }
    return streamUserProfile(currentUserId!);
  }

  // Update user profile
  Future<void> updateUserProfile(UserProfileModel profile) async {
    await _usersCollection.doc(profile.id).update(profile.toFirestore());
  }

  // Update specific fields
  Future<void> updateUserFields(
      String userId, Map<String, dynamic> fields) async {
    fields['updatedAt'] = Timestamp.now();
    await _usersCollection.doc(userId).update(fields);
  }

  // Complete onboarding
  Future<void> completeOnboarding(String userId) async {
    await updateUserFields(userId, {'onboardingCompleted': true});
  }

  // Update daily calorie goal
  Future<void> updateCalorieGoal(String userId, int calories) async {
    await updateUserFields(userId, {'dailyCalorieGoal': calories});
  }

  // Update macro goals
  Future<void> updateMacroGoals(
    String userId, {
    int? proteinG,
    int? carbsG,
    int? fatG,
  }) async {
    final fields = <String, dynamic>{};
    if (proteinG != null) fields['proteinGoalG'] = proteinG;
    if (carbsG != null) fields['carbsGoalG'] = carbsG;
    if (fatG != null) fields['fatGoalG'] = fatG;
    await updateUserFields(userId, fields);
  }

  // Update weight
  Future<void> updateCurrentWeight(String userId, double weightKg) async {
    await updateUserFields(userId, {'currentWeightKg': weightKg});
  }

  // Update target weight
  Future<void> updateTargetWeight(String userId, double weightKg) async {
    await updateUserFields(userId, {'targetWeightKg': weightKg});
  }

  // Update dietary preferences
  Future<void> updateDietaryPreferences(
      String userId, List<String> preferences) async {
    await updateUserFields(userId, {'dietaryPreferences': preferences});
  }

  // Update allergies
  Future<void> updateAllergies(String userId, List<String> allergies) async {
    await updateUserFields(userId, {'allergies': allergies});
  }

  // Delete user profile
  Future<void> deleteUserProfile(String userId) async {
    await _usersCollection.doc(userId).delete();
  }

  // Check if user exists
  Future<bool> userExists(String userId) async {
    final doc = await _usersCollection.doc(userId).get();
    return doc.exists;
  }

  // Check if onboarding is completed
  Future<bool> isOnboardingCompleted(String userId) async {
    final profile = await getUserProfile(userId);
    return profile?.onboardingCompleted ?? false;
  }
}
