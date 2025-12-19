import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  // Sign in with email and password
  Future<Either<Failure, UserEntity>> signInWithEmailPassword({
    required String email,
    required String password,
  });

  // Sign up with email and password
  Future<Either<Failure, UserEntity>> signUpWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  });

  // Sign in with Google
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  // Sign out
  Future<Either<Failure, void>> signOut();

  // Get current user
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  // Stream of auth state changes
  Stream<UserEntity?> watchAuthState();

  // Check if user is onboarded
  Future<bool> isOnboarded();

  // Set onboarded status
  Future<void> setOnboarded(bool value);

  // Reset password
  Future<Either<Failure, void>> resetPassword(String email);

  // Update user profile
  Future<Either<Failure, UserEntity>> updateProfile({
    String? displayName,
    String? photoUrl,
  });
}
