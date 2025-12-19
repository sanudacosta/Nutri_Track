import 'dart:async';
import 'dart:developer' as developer;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/sign_in_with_email_password.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up_with_email_password.dart';
import '../../../shared/providers/auth_providers.dart';

part 'auth_controller.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(UserEntity user) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(String message) = _Error;
}

class AuthController extends StateNotifier<AuthState> {
  final SignInWithEmailPassword _signInWithEmailPassword;
  final SignUpWithEmailPassword _signUpWithEmailPassword;
  final SignInWithGoogle _signInWithGoogle;
  final SignOut _signOut;

  AuthController({
    required SignInWithEmailPassword signInWithEmailPassword,
    required SignUpWithEmailPassword signUpWithEmailPassword,
    required SignInWithGoogle signInWithGoogle,
    required SignOut signOut,
  }) : _signInWithEmailPassword = signInWithEmailPassword,
       _signUpWithEmailPassword = signUpWithEmailPassword,
       _signInWithGoogle = signInWithGoogle,
       _signOut = signOut,
       super(const AuthState.initial());

  Future<void> signInWithEmailPassword(String email, String password) async {
    developer.log(
      'AuthController: Starting sign in...',
      name: 'AuthController',
    );
    state = const AuthState.loading();

    try {
      // Add an overall timeout for the entire operation
      final result =
          await _signInWithEmailPassword(
            SignInParams(email: email, password: password),
          ).timeout(
            const Duration(seconds: 45),
            onTimeout: () {
              developer.log(
                ' AuthController: Sign in operation timed out',
                name: 'AuthController',
              );
              throw Exception(
                'Sign in took too long. Please check your internet connection and try again.',
              );
            },
          );

      result.fold(
        (failure) {
          developer.log(
            ' AuthController: Sign in failed: ${failure.message}',
            name: 'AuthController',
          );
          state = AuthState.error(failure.message);
        },
        (user) {
          developer.log(
            ' AuthController: Sign in successful: ${user.email}',
            name: 'AuthController',
          );
          state = AuthState.authenticated(user);
        },
      );
    } catch (e) {
      developer.log(
        ' AuthController: Exception during sign in: $e',
        name: 'AuthController',
      );
      state = AuthState.error(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> signUpWithEmailPassword(
    String email,
    String password,
    String displayName,
  ) async {
    state = const AuthState.loading();

    final result = await _signUpWithEmailPassword(
      SignUpParams(email: email, password: password, displayName: displayName),
    );

    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();

    final result = await _signInWithGoogle(NoParams());

    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> signOut() async {
    state = const AuthState.loading();

    final result = await _signOut(NoParams());

    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (_) => state = const AuthState.unauthenticated(),
    );
  }
}

// Provider
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(
      signInWithEmailPassword: ref.watch(signInWithEmailPasswordProvider),
      signUpWithEmailPassword: ref.watch(signUpWithEmailPasswordProvider),
      signInWithGoogle: ref.watch(signInWithGoogleProvider),
      signOut: ref.watch(signOutProvider),
    );
  },
);
