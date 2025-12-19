import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/weight_log_model.dart';
import '../../data/repositories/progress_repository.dart';
import '../../../shared/presentation/providers/user_provider.dart';

// Repository provider
final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository();
});

// Weight logs stream
final weightLogsProvider = StreamProvider<List<WeightLogModel>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value([]);
  
  final repository = ref.watch(progressRepositoryProvider);
  return repository.streamWeightLogs(userId);
});

// Latest weight log
final latestWeightProvider = FutureProvider<WeightLogModel?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  
  final repository = ref.watch(progressRepositoryProvider);
  return repository.getLatestWeightLog(userId);
});

// Weight statistics
final weightStatisticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return {
      'currentWeight': 0.0,
      'startWeight': 0.0,
      'lowestWeight': 0.0,
      'highestWeight': 0.0,
      'totalChange': 0.0,
      'averageWeight': 0.0,
      'logCount': 0,
    };
  }
  
  final repository = ref.watch(progressRepositoryProvider);
  return repository.getWeightStatistics(userId);
});

// Weekly weight chart data
final weeklyWeightChartProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  
  final repository = ref.watch(progressRepositoryProvider);
  return repository.getWeeklyWeightData(userId);
});

// Monthly weight chart data
final monthlyWeightChartProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  
  final repository = ref.watch(progressRepositoryProvider);
  return repository.getMonthlyWeightData(userId);
});

// Progress state notifier for mutations
class ProgressStateNotifier extends StateNotifier<AsyncValue<void>> {
  final ProgressRepository _repository;
  final String? _userId;

  ProgressStateNotifier(this._repository, this._userId) 
      : super(const AsyncValue.data(null));

  Future<bool> addWeightLog(WeightLogModel log) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.addWeightLog(_userId, log);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> updateWeightLog(WeightLogModel log) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.updateWeightLog(_userId, log);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> deleteWeightLog(String logId) async {
    if (_userId == null) return false;
    
    try {
      state = const AsyncValue.loading();
      await _repository.deleteWeightLog(_userId, logId);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final progressStateProvider = StateNotifierProvider<ProgressStateNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(progressRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  return ProgressStateNotifier(repository, userId);
});

// Weight goal progress
final weightGoalProgressProvider = Provider<Map<String, dynamic>>((ref) {
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  final weightStats = ref.watch(weightStatisticsProvider).valueOrNull;
  
  if (profile == null || weightStats == null) {
    return {
      'currentWeight': 0.0,
      'targetWeight': 0.0,
      'startWeight': 0.0,
      'progressPercentage': 0.0,
      'remainingKg': 0.0,
      'isGaining': false,
    };
  }
  
  final currentWeight = profile.currentWeightKg ?? 0.0;
  final targetWeight = profile.targetWeightKg ?? currentWeight;
  final startWeight = weightStats['startWeight'] as double? ?? currentWeight;
  
  // Calculate progress
  final totalChange = targetWeight - startWeight;
  final currentChange = currentWeight - startWeight;
  
  double progressPercentage = 0.0;
  if (totalChange != 0) {
    progressPercentage = (currentChange / totalChange * 100).clamp(0, 100);
  }
  
  final remainingKg = (targetWeight - currentWeight).abs();
  final isGaining = targetWeight > startWeight;
  
  return {
    'currentWeight': currentWeight,
    'targetWeight': targetWeight,
    'startWeight': startWeight,
    'progressPercentage': progressPercentage,
    'remainingKg': remainingKg,
    'isGaining': isGaining,
  };
});
