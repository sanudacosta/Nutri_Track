import 'dart:developer' as developer;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/network_utils.dart';
import '../models/user_model.dart';

/// Authentication Remote Data Source
///
/// Common login issues and solutions:
/// 1. App hangs on login: Usually network connectivity or Firebase timeout
/// 2. "No address associated with hostname": DNS/network issue
/// 3. "Network request failed": Poor internet connection
/// 4. App takes too long: Firebase servers may be slow
///
/// Implemented fixes:
/// - 30s timeout on Firebase Auth
/// - 15s timeout on Firestore operations
/// - Network connectivity checks before authentication
/// - Comprehensive error handling and user feedback
abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<UserModel> signUpWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  });

  Future<UserModel> signInWithGoogle();

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();

  Stream<UserModel?> watchAuthState();

  Future<void> resetPassword(String email);

  Future<UserModel> updateProfile({String? displayName, String? photoUrl});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
    required this.googleSignIn,
  });

  @override
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      developer.log('Starting sign in for: $email', name: 'Auth');

      // Check network connectivity first
      final hasNetwork = await NetworkUtils.hasNetworkConnection();
      if (!hasNetwork) {
        developer.log('No network connection detected', name: 'Auth');
        throw Exception(NetworkUtils.getNetworkErrorMessage());
      }

      final canReachFirebase = await NetworkUtils.canReachFirebase();
      if (!canReachFirebase) {
        developer.log('Cannot reach Firebase servers', name: 'Auth');
        throw Exception(
          'Cannot reach authentication server. Please check your internet connection and try again.',
        );
      }

      // Add timeout to prevent hanging
      final credential = await firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              developer.log('Sign in timed out after 30 seconds', name: 'Auth');
              throw Exception(
                'Sign in timed out. Please check your internet connection and try again.',
              );
            },
          );

      if (credential.user == null) {
        developer.log('Sign in failed: credential.user is null', name: 'Auth');
        throw Exception('Failed to sign in');
      }

      developer.log(
        'Firebase Auth successful, uid: ${credential.user!.uid}',
        name: 'Auth',
      );

      // Get user data from Firestore with timeout
      final userDoc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(credential.user!.uid)
          .get()
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              developer.log(
                'Firestore get timed out after 15 seconds',
                name: 'Auth',
              );
              throw Exception(
                'Database connection timed out. Please check your internet connection.',
              );
            },
          );

      developer.log('Firestore doc exists: ${userDoc.exists}', name: 'Auth');

      if (!userDoc.exists) {
        developer.log('Creating new user document...', name: 'Auth');
        // Create user document if it doesn't exist
        final userModel = UserModel(
          id: credential.user!.uid,
          email: email,
          displayName: credential.user!.displayName ?? email.split('@').first,
          role: AppConstants.userRole,
          photoUrl: credential.user!.photoURL,
          phoneNumber: credential.user!.phoneNumber,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await firestore
            .collection(AppConstants.usersCollection)
            .doc(credential.user!.uid)
            .set(userModel.toFirestore())
            .timeout(
              const Duration(seconds: 15),
              onTimeout: () {
                developer.log(
                  'Firestore set timed out after 15 seconds',
                  name: 'Auth',
                );
                throw Exception(
                  'Failed to create user profile. Please check your internet connection.',
                );
              },
            );

        developer.log('User document created successfully', name: 'Auth');
        return userModel;
      }

      developer.log('Parsing existing user document...', name: 'Auth');
      final data = userDoc.data();
      developer.log('Document data: $data', name: 'Auth');

      final userModel = UserModel.fromFirestore(userDoc);
      developer.log('User model created: ${userModel.email}', name: 'Auth');
      return userModel;
    } on FirebaseAuthException catch (e) {
      developer.log('FirebaseAuthException: ${e.code}', name: 'Auth');
      throw Exception(_getAuthErrorMessage(e.code));
    } on FirebaseException catch (e) {
      developer.log('FirebaseException: ${e.code}', name: 'Auth');
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e, stackTrace) {
      developer.log(
        'Exception: $e',
        name: 'Auth',
        error: e,
        stackTrace: stackTrace,
      );

      // Handle specific error types
      if (e.toString().contains('invalid-credential') ||
          e.toString().contains('INVALID_LOGIN_CREDENTIALS')) {
        throw Exception('Invalid email or password');
      } else if (e.toString().contains('network') ||
          e.toString().contains('timeout') ||
          e.toString().contains('connection') ||
          e.toString().contains('No address associated with hostname')) {
        throw Exception(
          'Network connection failed. Please check your internet connection and try again.',
        );
      } else if (e.toString().contains('timed out')) {
        throw Exception(
          'Request timed out. Please check your internet connection and try again.',
        );
      }

      rethrow;
    }
  }

  @override
  Future<UserModel> signUpWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Failed to create user');
      }

      // Update display name
      await credential.user!.updateDisplayName(displayName);

      // Create user document in Firestore
      final userModel = UserModel(
        id: credential.user!.uid,
        email: email,
        displayName: displayName,
        role: AppConstants.userRole,
        photoUrl: null,
        phoneNumber: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await firestore
          .collection(AppConstants.usersCollection)
          .doc(credential.user!.uid)
          .set(userModel.toFirestore());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } on FirebaseException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      if (e.toString().contains('email-already-in-use')) {
        throw Exception('This email is already registered');
      }
      throw Exception('An unexpected error occurred. Please try again.');
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception('Google sign in aborted');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await firebaseAuth.signInWithCredential(
        credential,
      );

      if (userCredential.user == null) {
        throw Exception('Failed to sign in with Google');
      }

      // Check if user exists in Firestore
      final userDoc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        return UserModel.fromFirestore(userDoc);
      }

      // Create new user document
      final userModel = UserModel(
        id: userCredential.user!.uid,
        email: userCredential.user!.email!,
        displayName: userCredential.user!.displayName ?? 'User',
        role: AppConstants.userRole,
        photoUrl: userCredential.user!.photoURL,
        phoneNumber: userCredential.user!.phoneNumber,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await firestore
          .collection(AppConstants.usersCollection)
          .doc(userCredential.user!.uid)
          .set(userModel.toFirestore());

      return userModel;
    } catch (e) {
      throw Exception('Google sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await Future.wait([firebaseAuth.signOut(), googleSignIn.signOut()]);
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final currentUser = firebaseAuth.currentUser;
      if (currentUser == null) return null;

      final userDoc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) return null;

      return UserModel.fromFirestore(userDoc);
    } catch (e) {
      throw Exception('Failed to get current user: ${e.toString()}');
    }
  }

  @override
  Stream<UserModel?> watchAuthState() {
    return firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;

      final userDoc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) return null;

      return UserModel.fromFirestore(userDoc);
    });
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception('Failed to send password reset email: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final currentUser = firebaseAuth.currentUser;
      if (currentUser == null) {
        throw Exception('No user logged in');
      }

      // Update Firebase Auth profile
      if (displayName != null) {
        await currentUser.updateDisplayName(displayName);
      }
      if (photoUrl != null) {
        await currentUser.updatePhotoURL(photoUrl);
      }

      // Update Firestore document
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (displayName != null) updates['displayName'] = displayName;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      await firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .update(updates);

      // Fetch updated user
      final userDoc = await firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .get();

      return UserModel.fromFirestore(userDoc);
    } catch (e) {
      throw Exception('Failed to update profile: ${e.toString()}');
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password. Please try again';
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Invalid email or password';
      case 'email-already-in-use':
        return 'This email is already registered. Try signing in instead';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters';
      case 'user-disabled':
        return 'This account has been disabled. Contact support';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again';
      case 'unavailable':
        return 'Service temporarily unavailable. Please try again in a moment';
      case 'deadline-exceeded':
        return 'Request timed out. Please check your internet connection';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action';
      case 'credential-already-in-use':
        return 'This credential is already associated with another account';
      case 'expired-action-code':
        return 'This link has expired. Please request a new one';
      case 'invalid-action-code':
        return 'This link is invalid. Please request a new one';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
