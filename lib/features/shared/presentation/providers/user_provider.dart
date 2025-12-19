import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/user_repository.dart';

// Repository provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

// Current Firebase user stream
final firebaseAuthStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Current user ID
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(firebaseAuthStateProvider);
  return authState.valueOrNull?.uid;
});

// Current user profile stream
final userProfileStreamProvider = StreamProvider<UserProfileModel?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  
  final repository = ref.watch(userRepositoryProvider);
  return repository.streamUserProfile(userId);
});

// User profile future (one-time fetch)
final userProfileFutureProvider = FutureProvider<UserProfileModel?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUserProfile(userId);
});

// Onboarding completed check
final onboardingCompletedProvider = Provider<bool>((ref) {
  final profile = ref.watch(userProfileStreamProvider);
  return profile.valueOrNull?.onboardingCompleted ?? false;
});

// User state notifier for mutations
class UserStateNotifier extends StateNotifier<AsyncValue<UserProfileModel?>> {
  final UserRepository _repository;
  final String? _userId;

  UserStateNotifier(this._repository, this._userId) 
      : super(const AsyncValue.loading()) {
    if (_userId != null) {
      _loadUser();
    } else {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> _loadUser() async {
    try {
      final profile = await _repository.getUserProfile(_userId!);
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createProfile(UserProfileModel profile) async {
    try {
      state = const AsyncValue.loading();
      await _repository.createUserProfile(profile);
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> updateProfile(UserProfileModel profile) async {
    try {
      await _repository.updateUserProfile(profile);
      state = AsyncValue.data(profile);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> completeOnboarding() async {
    if (_userId == null) return;
    try {
      await _repository.completeOnboarding(_userId);
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data(current.copyWith(onboardingCompleted: true));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateCalorieGoal(int calories) async {
    if (_userId == null) return;
    try {
      await _repository.updateCalorieGoal(_userId, calories);
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data(current.copyWith(dailyCalorieGoal: calories));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateWeight(double weightKg) async {
    if (_userId == null) return;
    try {
      await _repository.updateCurrentWeight(_userId, weightKg);
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncValue.data(current.copyWith(currentWeightKg: weightKg));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    if (_userId != null) {
      await _loadUser();
    }
  }
}

final userStateProvider = StateNotifierProvider<UserStateNotifier, AsyncValue<UserProfileModel?>>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  return UserStateNotifier(repository, userId);
});
