import 'package:cloud_firestore/cloud_firestore.dart';

class WeightLogModel {
  final String id;
  final String userId;
  final double weightKg;
  final DateTime loggedAt;
  final String? notes;
  final String? photoUrl;
  final DateTime createdAt;

  WeightLogModel({
    required this.id,
    required this.userId,
    required this.weightKg,
    required this.loggedAt,
    this.notes,
    this.photoUrl,
    required this.createdAt,
  });

  factory WeightLogModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WeightLogModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      weightKg: (data['weightKg'] ?? 0).toDouble(),
      loggedAt: (data['loggedAt'] as Timestamp).toDate(),
      notes: data['notes'],
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'weightKg': weightKg,
      'loggedAt': Timestamp.fromDate(loggedAt),
      'notes': notes,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  WeightLogModel copyWith({
    String? id,
    String? userId,
    double? weightKg,
    DateTime? loggedAt,
    String? notes,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return WeightLogModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weightKg: weightKg ?? this.weightKg,
      loggedAt: loggedAt ?? this.loggedAt,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
