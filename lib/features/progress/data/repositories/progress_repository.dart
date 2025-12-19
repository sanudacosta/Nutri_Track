import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/weight_log_model.dart';

class ProgressRepository {
  final FirebaseFirestore _firestore;

  ProgressRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Collection reference
  CollectionReference<Map<String, dynamic>> _weightLogsCollection(
          String userId) =>
      _firestore.collection('users').doc(userId).collection('weight_logs');

  // ==================== Weight Logs ====================

  // Add weight log
  Future<String> addWeightLog(String userId, WeightLogModel log) async {
    final docRef = await _weightLogsCollection(userId).add(log.toFirestore());
    
    // Also update current weight in user profile
    await _firestore.collection('users').doc(userId).update({
      'currentWeightKg': log.weightKg,
      'updatedAt': Timestamp.now(),
    });
    
    return docRef.id;
  }

  // Get all weight logs
  Future<List<WeightLogModel>> getWeightLogs(String userId) async {
    final snapshot = await _weightLogsCollection(userId)
        .orderBy('loggedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => WeightLogModel.fromFirestore(doc)).toList();
  }

  // Get weight logs for date range
  Future<List<WeightLogModel>> getWeightLogsForRange(
      String userId, DateTime startDate, DateTime endDate) async {
    final snapshot = await _weightLogsCollection(userId)
        .where('loggedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('loggedAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('loggedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => WeightLogModel.fromFirestore(doc)).toList();
  }

  // Stream weight logs
  Stream<List<WeightLogModel>> streamWeightLogs(String userId) {
    return _weightLogsCollection(userId)
        .orderBy('loggedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => WeightLogModel.fromFirestore(doc)).toList());
  }

  // Get latest weight log
  Future<WeightLogModel?> getLatestWeightLog(String userId) async {
    final snapshot = await _weightLogsCollection(userId)
        .orderBy('loggedAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return WeightLogModel.fromFirestore(snapshot.docs.first);
    }
    return null;
  }

  // Get weight log by ID
  Future<WeightLogModel?> getWeightLog(String userId, String logId) async {
    final doc = await _weightLogsCollection(userId).doc(logId).get();
    if (doc.exists) {
      return WeightLogModel.fromFirestore(doc);
    }
    return null;
  }

  // Update weight log
  Future<void> updateWeightLog(String userId, WeightLogModel log) async {
    await _weightLogsCollection(userId).doc(log.id).update(log.toFirestore());
  }

  // Delete weight log
  Future<void> deleteWeightLog(String userId, String logId) async {
    await _weightLogsCollection(userId).doc(logId).delete();
  }

  // Get weight statistics
  Future<Map<String, dynamic>> getWeightStatistics(String userId) async {
    final logs = await getWeightLogs(userId);
    
    if (logs.isEmpty) {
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

    final weights = logs.map((l) => l.weightKg).toList();
    final currentWeight = weights.first;
    final startWeight = weights.last;
    final lowestWeight = weights.reduce((a, b) => a < b ? a : b);
    final highestWeight = weights.reduce((a, b) => a > b ? a : b);
    final totalChange = currentWeight - startWeight;
    final averageWeight = weights.reduce((a, b) => a + b) / weights.length;

    return {
      'currentWeight': currentWeight,
      'startWeight': startWeight,
      'lowestWeight': lowestWeight,
      'highestWeight': highestWeight,
      'totalChange': totalChange,
      'averageWeight': averageWeight,
      'logCount': logs.length,
    };
  }

  // Get weekly weight data for chart
  Future<List<Map<String, dynamic>>> getWeeklyWeightData(String userId) async {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    
    final logs = await getWeightLogsForRange(userId, sevenDaysAgo, now);
    
    // Group by day
    final Map<String, double> dailyWeights = {};
    for (final log in logs) {
      final dateStr = '${log.loggedAt.month}/${log.loggedAt.day}';
      dailyWeights[dateStr] = log.weightKg;
    }

    return dailyWeights.entries
        .map((e) => {'date': e.key, 'weight': e.value})
        .toList();
  }

  // Get monthly weight data for chart
  Future<List<Map<String, dynamic>>> getMonthlyWeightData(String userId) async {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    
    final logs = await getWeightLogsForRange(userId, thirtyDaysAgo, now);
    
    // Get weekly averages
    final List<Map<String, dynamic>> weeklyData = [];
    for (int week = 0; week < 4; week++) {
      final weekStart = thirtyDaysAgo.add(Duration(days: week * 7));
      final weekEnd = weekStart.add(const Duration(days: 7));
      
      final weekLogs = logs.where((log) =>
          log.loggedAt.isAfter(weekStart) && log.loggedAt.isBefore(weekEnd));
      
      if (weekLogs.isNotEmpty) {
        final avgWeight =
            weekLogs.map((l) => l.weightKg).reduce((a, b) => a + b) /
                weekLogs.length;
        weeklyData.add({
          'week': 'Week ${week + 1}',
          'weight': avgWeight,
        });
      }
    }

    return weeklyData;
  }
}
