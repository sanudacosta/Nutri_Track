import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../auth/data/datasources/auth_local_datasource.dart';
import '../../auth/data/datasources/auth_remote_datasource.dart';
import '../../auth/data/repositories/auth_repository_impl.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../../auth/domain/usecases/get_current_user.dart';
import '../../auth/domain/usecases/sign_in_with_email_password.dart';
import '../../auth/domain/usecases/sign_in_with_google.dart';
import '../../auth/domain/usecases/sign_out.dart';
import '../../auth/domain/usecases/sign_up_with_email_password.dart';

part 'auth_providers.g.dart';

// Data Sources
@riverpod
AuthRemoteDataSource authRemoteDataSource(AuthRemoteDataSourceRef ref) {
  return AuthRemoteDataSourceImpl(
    firebaseAuth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    googleSignIn: GoogleSignIn(),
  );
}

@riverpod
AuthLocalDataSource authLocalDataSource(AuthLocalDataSourceRef ref) {
  return AuthLocalDataSourceImpl();
}

// Repository
@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
  );
}

// Use Cases
@riverpod
SignInWithEmailPassword signInWithEmailPassword(
    SignInWithEmailPasswordRef ref) {
  return SignInWithEmailPassword(ref.watch(authRepositoryProvider));
}

@riverpod
SignUpWithEmailPassword signUpWithEmailPassword(
    SignUpWithEmailPasswordRef ref) {
  return SignUpWithEmailPassword(ref.watch(authRepositoryProvider));
}

@riverpod
SignInWithGoogle signInWithGoogle(SignInWithGoogleRef ref) {
  return SignInWithGoogle(ref.watch(authRepositoryProvider));
}

@riverpod
SignOut signOut(SignOutRef ref) {
  return SignOut(ref.watch(authRepositoryProvider));
}

@riverpod
GetCurrentUser getCurrentUser(GetCurrentUserRef ref) {
  return GetCurrentUser(ref.watch(authRepositoryProvider));
}

// Auth State Stream
@riverpod
Stream<User?> authStateChanges(AuthStateChangesRef ref) {
  return FirebaseAuth.instance.authStateChanges();
}

// Check if onboarded
@riverpod
Future<bool> isOnboarded(IsOnboardedRef ref) async {
  final repository = ref.watch(authRepositoryProvider);
  return await repository.isOnboarded();
}
